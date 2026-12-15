"""Gera o prompt da LLM a partir do questionário e dos textos em wiki/anotacao/prompt/.

Saídas em wiki/anotacao/prompt/:
- validador.json: corpo para criar o prompt em lote no validador (POST /projects/{id}/prompts);
  faltam provider, model e llm_config_id, que dependem do projeto;
- prompt-completo.txt: versão de uma chamada só, com as perguntas embutidas, para usar fora
  do validador; troque {{document_text}} pelo texto da sentença.

Uso, na raiz do repositório: uv run python wiki/anotacao/scripts/gerar_prompt.py
"""

import json
from pathlib import Path

PASTA = Path(__file__).resolve().parent.parent
PROMPT = PASTA / "prompt"
ROTULO = "v2.1 · livro de códigos 2.1 (definitivo)"


def bloco_de_perguntas(perguntas: list[dict], numerar: bool = True) -> str:
    """Reproduz o bloco que o validador monta (services/llm_runner.py, _build_questions_block).

    numerar=False omite o número que o validador acrescenta; os rótulos já começam com ele.
    """
    linhas = []
    for i, q in enumerate(perguntas, 1):
        rotulo = f"{i}. {q['label']}" if numerar else q["label"]
        valores = (q.get("options") or {}).get("values", [])
        multi = (
            "múltipla escolha, responda com lista JSON de todas as opções aplicáveis"
            if q["question_type"] == "multichoice"
            else ""
        )
        if valores:
            prefixo = f"{multi}; " if multi else ""
            cabecalho = f"{rotulo} [{prefixo}valores permitidos: {', '.join(valores)}]"
        elif multi:
            cabecalho = f"{rotulo} [{multi}]"
        else:
            cabecalho = rotulo
        orientacao = q.get("description")
        linhas.append(f"{cabecalho}\n   Orientação: {orientacao}" if orientacao else cabecalho)
    return "\n".join(linhas)


def prompt_completo(sistema: str, raciocinio: str, resposta: str, bloco: str) -> str:
    """Junta as duas etapas do validador em uma chamada: análise e, no fim, o JSON."""
    regras = resposta.split("{{questions_block}}", 1)[1].strip()
    regras = regras.replace(
        "Responda APENAS com um objeto JSON",
        "Ao final da análise, escreva um bloco ```json com um único objeto JSON",
    ).replace("Sem texto fora do JSON.", "Nada depois do bloco JSON.")
    corpo = raciocinio.replace("{{questions_block}}", bloco).replace(
        "Não use JSON nesta etapa. ", ""
    )
    return (
        f"### Instrução de sistema\n\n{sistema.strip()}\n\n"
        f"### Mensagem\n\n{corpo.strip()}\n\nRESPOSTA FINAL\n{regras}\n"
    )


def main() -> None:
    questionario = json.loads((PASTA / "questionario.json").read_text(encoding="utf-8"))
    perguntas = sorted(
        (q for q in questionario["questions"] if not q.get("exclude_from_eval")),
        key=lambda q: q["order_index"],
    )
    sistema = (PROMPT / "sistema.txt").read_text(encoding="utf-8")
    raciocinio = (PROMPT / "raciocinio.txt").read_text(encoding="utf-8")
    resposta = (PROMPT / "resposta.txt").read_text(encoding="utf-8")

    corpo_api = {
        "is_batch": True,
        "label": ROTULO,
        "system_prompt": sistema.strip(),
        "cot_prompt": raciocinio.strip(),
        "structured_prompt": resposta.strip(),
        "provider": "PREENCHER (ex.: openrouter)",
        "model": "PREENCHER (o mesmo modelo da configuração de LLM do projeto)",
        "llm_config_id": "PREENCHER (id da configuração de LLM do projeto)",
    }
    (PROMPT / "validador.json").write_text(
        json.dumps(corpo_api, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    texto = prompt_completo(sistema, raciocinio, resposta, bloco_de_perguntas(perguntas, numerar=False))
    (PROMPT / "prompt-completo.txt").write_text(texto, encoding="utf-8")
    print(f"{len(perguntas)} perguntas; arquivos gravados em {PROMPT}")


if __name__ == "__main__":
    main()
