# /// script
# requires-python = ">=3.11"
# dependencies = ["httpx>=0.27"]
# ///
"""Anota com a LLM os julgados da base CJPG, com o livro de códigos e o prompt v2.1.

Reproduz o fluxo em lote do validador (LegalAnno), testado nas 24 sentenças da oficina:
1. análise: instrução de sistema + raciocinio.txt, com a sentença e o bloco de perguntas;
2. resposta: resposta.txt, com a análise, devolvendo um JSON por rótulo de pergunta.
Depois aplica as regras de aplicabilidade do questionário (perguntas condicionais).

Entrada: <pasta>/textos/<cd_doc>.txt (gerados por baixar_base_cjpg.R).
Saída: <pasta>/llm/<cd_doc>.json, um por julgado. Julgados já anotados são pulados,
então o script pode ser interrompido e retomado.

A chave vem da variável OPEN_ROUTER_API_KEY (ou OPENROUTER_API_KEY), do ambiente ou do
~/.Renviron. Ela nunca é impressa nem gravada.

Uso, na raiz do repositório:
  uv run wiki/anotacao/scripts/anotar_llm.py wiki/anotacao/dados/cjpg_20261101_20261130 --limite 5
  uv run wiki/anotacao/scripts/anotar_llm.py wiki/anotacao/dados/cjpg_20261101_20261130
"""

from __future__ import annotations

import argparse
import asyncio
import importlib.util
import json
import os
import random
import re
import sys
import time
import unicodedata
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import httpx

ANOTACAO = Path(__file__).resolve().parent.parent
PROMPT = ANOTACAO / "prompt"
URL = "https://openrouter.ai/api/v1/chat/completions"
MODELO_PADRAO = "gpt-6-luna"
VERSAO_PROMPT = "v2.1"
MAX_CARACTERES = 250_000  # sentenças maiores são cortadas no meio (registrado no resultado)
MAX_TOKENS_SAIDA = 8192
TENTATIVAS = 5

_PREFIXO = re.compile(r"^(\d+\.\s*)+")
_SUFIXO_COLCHETE = re.compile(r"\s*\[[^\]]*\]\s*$")


# ---------------------------------------------------------------- configuração

def ler_chave() -> str:
    for nome in ("OPEN_ROUTER_API_KEY", "OPENROUTER_API_KEY"):
        if os.environ.get(nome):
            return os.environ[nome]
    renviron = Path.home() / ".Renviron"
    if renviron.exists():
        for linha in renviron.read_text(encoding="utf-8").splitlines():
            nome, _, valor = linha.partition("=")
            if nome.strip() in ("OPEN_ROUTER_API_KEY", "OPENROUTER_API_KEY") and valor.strip():
                return valor.strip().strip("'\"")
    sys.exit("Chave da OpenRouter não encontrada (OPEN_ROUTER_API_KEY no ambiente ou no ~/.Renviron).")


def carregar_gerador() -> Any:
    """Importa gerar_prompt.py, que monta o bloco de perguntas igual ao do validador."""
    spec = importlib.util.spec_from_file_location("gerar_prompt", Path(__file__).with_name("gerar_prompt.py"))
    modulo = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    spec.loader.exec_module(modulo)
    return modulo


def carregar_perguntas() -> tuple[list[dict], list[dict]]:
    questionario = json.loads((ANOTACAO / "questionario.json").read_text(encoding="utf-8"))
    perguntas = sorted(
        (q for q in questionario["questions"] if not q.get("exclude_from_eval")),
        key=lambda q: q["order_index"],
    )
    return perguntas, questionario["sections"]


# ---------------------------------------------------------------- chamada à API

async def chamar(cliente: httpx.AsyncClient, chave: str, modelo: str, sistema: str, mensagem: str) -> tuple[str, dict]:
    corpo = {
        "model": modelo,
        "messages": [{"role": "system", "content": sistema}, {"role": "user", "content": mensagem}],
        "max_tokens": MAX_TOKENS_SAIDA,
        "usage": {"include": True},
    }
    cabecalhos = {"Authorization": f"Bearer {chave}", "X-Title": "Esmat II - anotacao de sentencas"}
    ultimo_erro = ""
    for tentativa in range(TENTATIVAS):
        try:
            r = await cliente.post(URL, json=corpo, headers=cabecalhos)
            if r.status_code in (408, 409, 429) or r.status_code >= 500:
                ultimo_erro = f"HTTP {r.status_code}"
            else:
                r.raise_for_status()
                dados = r.json()
                if not dados.get("choices"):
                    ultimo_erro = f"sem choices: {str(dados.get('error'))[:200]}"
                else:
                    escolha = dados["choices"][0]
                    if escolha.get("finish_reason") == "length":
                        raise RuntimeError("resposta cortada pelo limite de tokens")
                    return escolha["message"].get("content") or "", dados.get("usage") or {}
        except (httpx.TimeoutException, httpx.TransportError) as e:
            ultimo_erro = f"{type(e).__name__}"
        except httpx.HTTPStatusError as e:
            # erro do cliente (ex.: 400, 401, 402): não adianta repetir
            raise RuntimeError(f"HTTP {e.response.status_code}: {e.response.text[:300]}") from e
        await asyncio.sleep(min(60, 2 ** tentativa * 3) + random.random() * 2)
    raise RuntimeError(f"falhou após {TENTATIVAS} tentativas ({ultimo_erro})")


# ---------------------------------------------------------------- leitura da resposta

def normalizar(rotulo: str) -> str:
    s = unicodedata.normalize("NFC", rotulo).split("\n", 1)[0].lower().strip()
    s = _PREFIXO.sub("", s)
    s = _SUFIXO_COLCHETE.sub("", s)
    return s.strip().rstrip("?.:;")


def ler_json(texto: str) -> dict:
    t = texto.strip()
    if t.startswith("```"):
        t = t.split("\n", 1)[1] if "\n" in t else t
        t = t.rsplit("```", 1)[0]
    inicio, fim = t.find("{"), t.rfind("}")
    if inicio < 0 or fim < 0:
        raise ValueError("resposta sem objeto JSON")
    t = t[inicio : fim + 1]
    try:
        return json.loads(t)
    except json.JSONDecodeError:
        return json.loads(re.sub(r",\s*([}\]])", r"\1", t))


def casar(dados: dict, perguntas: list[dict]) -> dict[int, Any]:
    """Valor de cada pergunta (pela ordem), casando a chave do JSON pelo rótulo normalizado."""
    por_rotulo = {normalizar(k): v for k, v in dados.items()}
    respostas: dict[int, Any] = {}
    for i, q in enumerate(perguntas, 1):
        alvo = normalizar(q["label"])
        if alvo in por_rotulo:
            respostas[q["order_index"]] = por_rotulo[alvo]
        elif str(i) in dados:
            respostas[q["order_index"]] = dados[str(i)]
        else:
            respostas[q["order_index"]] = "__ausente__"
    return respostas


def validar(valor: Any, q: dict) -> tuple[Any, str | None]:
    """Converte para o tipo da pergunta; devolve (valor, problema)."""
    if valor is None or valor == "__ausente__":
        return None, ("chave ausente" if valor == "__ausente__" else None)
    tipo = q["question_type"]
    permitidos = (q.get("options") or {}).get("values", [])
    if tipo == "multichoice":
        itens = valor if isinstance(valor, list) else [valor]
        itens = [str(x).strip() for x in itens]
        fora = [x for x in itens if x not in permitidos]
        return [x for x in itens if x in permitidos], (f"fora da lista: {fora}" if fora else None)
    if tipo == "boolean":
        s = str(valor).strip()
        return (s, None) if s in ("Sim", "Não") else (None, f"valor inválido: {s}")
    if tipo == "categorical":
        s = str(valor).strip()
        return (s, None) if s in permitidos else (None, f"valor inválido: {s}")
    if tipo == "numeric":
        if isinstance(valor, (int, float)):
            return float(valor), None
        m = re.search(r"-?\d+(?:\.\d+)?", str(valor).replace(",", "."))
        return (float(m.group(0)), None) if m else (None, f"número inválido: {valor}")
    if tipo == "date":
        s = str(valor).strip()
        m = re.match(r"(\d{1,2})/(\d{1,2})/(\d{4})", s) or None
        if m:
            return f"{m.group(3)}-{int(m.group(2)):02d}-{int(m.group(1)):02d}", None
        m = re.match(r"(\d{4})-(\d{2})-(\d{2})", s)
        return (m.group(0), None) if m else (None, f"data inválida: {s}")
    return valor, None


def condicao_atendida(cond: dict | None, respostas: dict[int, Any]) -> bool:
    if not cond or not cond.get("items"):
        return True
    testes = []
    for item in cond["items"]:
        r = respostas.get(item["question_order_index"])
        testes.append(item["value"] in r if isinstance(r, list) else r == item["value"])
    return all(testes) if cond.get("logic", "AND") == "AND" else any(testes)


def aplicar_condicoes(respostas: dict[int, Any], perguntas: list[dict], secoes: list[dict]) -> list[int]:
    """Anula as perguntas que não se aplicam (como o validador faz); devolve quais foram anuladas."""
    cond_secao = {s["order_index"]: s.get("condition") for s in secoes}
    anuladas = []
    for q in perguntas:
        ok = condicao_atendida(q.get("condition"), respostas) and condicao_atendida(
            cond_secao.get(q["section_order_index"]), respostas
        )
        if not ok:
            if respostas.get(q["order_index"]) not in (None, []):
                anuladas.append(q["order_index"])
            respostas[q["order_index"]] = None
    return anuladas


# ---------------------------------------------------------------- anotação de um julgado

def preparar_texto(texto: str) -> tuple[str, bool]:
    if len(texto) <= MAX_CARACTERES:
        return texto, False
    metade = MAX_CARACTERES // 2
    return texto[:metade] + "\n\n[... trecho intermediário omitido por tamanho ...]\n\n" + texto[-metade:], True


async def anotar(
    arquivo: Path, saida: Path, cliente: httpx.AsyncClient, chave: str, modelo: str,
    textos_prompt: dict[str, str], bloco: str, perguntas: list[dict], secoes: list[dict],
) -> dict:
    cd_doc = arquivo.stem
    texto, cortado = preparar_texto(arquivo.read_text(encoding="utf-8"))
    resultado: dict[str, Any] = {
        "cd_doc": cd_doc, "modelo": modelo, "prompt": VERSAO_PROMPT,
        "data": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "texto_cortado": cortado, "caracteres": len(texto),
    }
    inicio = time.monotonic()
    try:
        analise, uso1 = await chamar(
            cliente, chave, modelo, textos_prompt["sistema"],
            textos_prompt["raciocinio"].replace("{{document_text}}", texto).replace("{{questions_block}}", bloco),
        )
        estruturada, uso2 = await chamar(
            cliente, chave, modelo, textos_prompt["sistema"],
            textos_prompt["resposta"].replace("{{extracted_cot}}", analise).replace("{{questions_block}}", bloco),
        )
        brutas = casar(ler_json(estruturada), perguntas)
        respostas: dict[int, Any] = {}
        problemas: dict[str, str] = {}
        for q in perguntas:
            valor, problema = validar(brutas[q["order_index"]], q)
            respostas[q["order_index"]] = valor
            if problema:
                problemas[str(q["order_index"] + 1)] = problema
        anuladas = aplicar_condicoes(respostas, perguntas, secoes)
        resultado.update(
            respostas={str(k + 1): v for k, v in respostas.items()},
            problemas=problemas,
            anuladas_por_condicao=[k + 1 for k in anuladas],
            analise=analise,
            estruturada=estruturada,
            uso={
                "tokens_entrada": (uso1.get("prompt_tokens") or 0) + (uso2.get("prompt_tokens") or 0),
                "tokens_saida": (uso1.get("completion_tokens") or 0) + (uso2.get("completion_tokens") or 0),
                "custo_usd": (uso1.get("cost") or 0) + (uso2.get("cost") or 0),
            },
            erro=None,
        )
    except Exception as e:  # noqa: BLE001 - o erro fica registrado e o julgado pode ser refeito
        resultado.update(respostas=None, erro=f"{type(e).__name__}: {e}")
    resultado["segundos"] = round(time.monotonic() - inicio, 1)
    destino = saida / f"{cd_doc}.json"
    if resultado["erro"] is None:
        destino.write_text(json.dumps(resultado, ensure_ascii=False, indent=1), encoding="utf-8")
        (saida / "erros" / f"{cd_doc}.json").unlink(missing_ok=True)
    else:
        (saida / "erros").mkdir(exist_ok=True)
        (saida / "erros" / f"{cd_doc}.json").write_text(json.dumps(resultado, ensure_ascii=False, indent=1), encoding="utf-8")
    return resultado


async def principal(args: argparse.Namespace) -> None:
    pasta = Path(args.pasta)
    textos = sorted((pasta / "textos").glob("*.txt"))
    saida = pasta / "llm"
    saida.mkdir(exist_ok=True)
    feitos = {p.stem for p in saida.glob("*.json")}
    pendentes = [t for t in textos if t.stem not in feitos]
    if args.limite:
        pendentes = pendentes[: args.limite]
    print(f"julgados: {len(textos)}; já anotados: {len(feitos)}; nesta rodada: {len(pendentes)}", flush=True)
    if not pendentes:
        return

    gerador = carregar_gerador()
    perguntas, secoes = carregar_perguntas()
    bloco = gerador.bloco_de_perguntas(perguntas)  # mesma numeração do validador, onde o prompt foi testado
    textos_prompt = {n: (PROMPT / f"{n}.txt").read_text(encoding="utf-8").strip() for n in ("sistema", "raciocinio", "resposta")}
    chave = ler_chave()

    semaforo = asyncio.Semaphore(args.concorrencia)
    custo, erros, feitos_agora = 0.0, 0, 0
    inicio = time.monotonic()
    async with httpx.AsyncClient(timeout=httpx.Timeout(600, connect=30)) as cliente:

        async def um(arquivo: Path) -> None:
            nonlocal custo, erros, feitos_agora
            async with semaforo:
                r = await anotar(arquivo, saida, cliente, chave, args.modelo, textos_prompt, bloco, perguntas, secoes)
            feitos_agora += 1
            if r["erro"]:
                erros += 1
            else:
                custo += r["uso"]["custo_usd"]
            if feitos_agora % 25 == 0 or feitos_agora == len(pendentes):
                minutos = (time.monotonic() - inicio) / 60
                print(f"  {feitos_agora}/{len(pendentes)} | erros {erros} | US$ {custo:.2f} | {minutos:.1f} min", flush=True)

        await asyncio.gather(*(um(a) for a in pendentes))
    print(f"fim: {feitos_agora - erros} anotados, {erros} com erro (em {saida / 'erros'}), US$ {custo:.2f}")


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("pasta", help="pasta da base, com a subpasta textos/")
    p.add_argument("--limite", type=int, default=0, help="anota só os N primeiros pendentes (piloto)")
    p.add_argument("--concorrencia", type=int, default=8, help="julgados anotados em paralelo")
    p.add_argument("--modelo", default=MODELO_PADRAO)
    asyncio.run(principal(p.parse_args()))


if __name__ == "__main__":
    main()
