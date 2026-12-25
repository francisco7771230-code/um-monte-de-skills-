# Um monte de skills

Coleção com **57 skills** para o [OpenCode](https://opencode.ai) (e compatíveis com `SKILL.md`, como Claude Code), focadas em **Roblox Studio**, desenvolvimento de jogos e criação cinematográfica.

Cada pasta é uma skill: um `SKILL.md` (as instruções que o agente carrega) e, quando existe, material de apoio em `references/`, `scripts/` e `exemplo/`.

## Destaques

| Skill | O que faz |
|---|---|
| `luta-magica-cinematica-roblox` | Cria uma luta/cutscene cinematográfica original no Roblox Studio em Luau puro (coreografia FK, câmera orbital validada, VFX de magia, iluminação "Eclipse Carmesim", UI, modelagem sem Blender). |
| `lihfolk` | Roteador de conhecimento Roblox (1.300+ notas). |
| `lihfolk-stud-voxel` | Voxel/LEGO-style no Roblox via Blender headless. |
| `building-3d-objects` / `building-maps` | Construção de objetos e mapas no Studio via MCP. |
| `roblox-*` | ~45 skills de Luau, arquitetura, UI, personagens, animação, VFX, física, rede, dados, segurança, performance, áudio, monetização, analytics, publicar, etc. |
| `criar-animacoes-roblox` | Analisa `.rbxl` e cria animações/VFX originais R6/R15. |
| `gambiarra-audio` | SFX cartunescos e design de som para Roblox. |
| `tower-defense` | Design e construção de tower defense (Roblox + geral). |

A lista completa com descrição de cada uma está em [`INDICE.md`](INDICE.md).
Para um guia rápido de "qual skill usar para cada tarefa de Roblox", veja [`ESTUDO_SKILLS_ROBLOX.md`](ESTUDO_SKILLS_ROBLOX.md).

## Como usar

**Opção 1 — copiar as pastas** para a sua pasta de skills do OpenCode:

```powershell
# baixe o ZIP (botão Code -> Download ZIP) e extraia em:
%USERPROFILE%\.config\opencode\skills\
```

**Opção 2 — clonar o repositório direto na pasta de skills** (vira uma pasta agrupadora; o OpenCode encontra as skills inclusive aninhadas):

```powershell
git clone https://github.com/francisco7771230-code/um-monte-de-skills-.git "$HOME\.config\opencode\skills\um-monte-de-skills"
```

**Opção 3 — projeto específico** (vale só dentro daquele projeto):

```powershell
git clone https://github.com/francisco7771230-code/um-monte-de-skills-.git "<projeto>\.opencode\skills\um-monte-de-skills"
```

**Outros agentes**: o OpenCode também lê `~/.claude/skills` e `~/.agents/skills`; para Claude Code, copie/clone em `~/.claude/skills/`.

Depois é só pedir a tarefa normalmente — o agente escolhe a skill pela descrição — ou invocar pelo ID, por exemplo `@luta-magica-cinematica-roblox`.

## Estrutura

```text
um-monte-de-skills/
├── README.md                  (este arquivo)
├── INDICE.md                  (indice das 57 skills com descricoes)
├── ESTUDO_SKILLS_ROBLOX.md    (roteiro de qual skill usar em cada tarefa)
├── building-3d-objects/
│   └── SKILL.md + ...
├── luta-magica-cinematica-roblox/
│   ├── SKILL.md
│   ├── references/
│   ├── scripts/
│   └── exemplo/
└── ... (57 skills no total)
```

## Observações

- As skills de terceiros mantêm os créditos e licenças dentro dos próprios arquivos; `luta-magica-cinematica-roblox` é original deste repositório (MIT, ver dentro da pasta).
- Algumas skills dependem de ferramentas externas citadas no próprio texto (Roblox Studio + Studio MCP, Node.js, Python, etc.).
