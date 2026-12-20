# Vantaris

Jogo de combate espacial vertical para iPhone. Projeto em Godot 4.6.3 com GDScript. O desenvolvimento acontece no Windows e a compilação nativa de iOS usa o GitHub Actions.

**Estado atual** — implementação inicial sem validação no editor ou em aparelho. Consulte [STATUS.md](STATUS.md), [próximas implementações](PROXIMAS_IMPLEMENTACOES.md) e o [guia de TestFlight](docs/IOS-TESTFLIGHT.md).

## Controles previstos

Abra project.godot no editor e inicie a cena principal quando autorizado. No Hangar, filtre a frota e toque em um card para abrir a prévia ampliada. Equipe a nave para alterar o apoio. Em Campanha, selecione o setor para ver o chefe e a recompensa antes de iniciar. Vença o Cérbero no primeiro setor para obter a Lince.

Em Piloto, escolha o talento central da via principal e até mais uma opção por linha. Na secundária, use outro ramo e duas linhas distintas. Há um ponto inicial e mais um a cada 550 XP até o limite de seis. Para trocar um talento, toque em outro da mesma linha. Para remover uma escolha comum, toque nela novamente. Trocar de especialização devolve os pontos das vias alteradas.

- No iPhone, arraste para se mover. O tiro é automático. O centro branco indica a região vulnerável. Use o botão da habilidade quando a recarga terminar.
- No Windows, arraste com o botão esquerdo ou use as setas. Espaço ou Enter ativa o especial. Esc pausa ou volta.
- A Sobrecarga aparece aos 2 segundos. A cada cinco abates surge outro item, na sequência Escudo, Reparo, Amplificador e Sobrecarga. Aproxime-se para coletar. Evite o núcleo dos tiros vermelhos e saia da zona de aviso do laser antes da descarga. Cada resultado concede créditos e XP conforme a pontuação.

## Onde editar

| Conteúdo | Arquivo ou diretório |
| --- | --- |
| Versão, resolução, renderização e cena de entrada | project.godot |
| Configuração Apple e ferramentas | scripts/ios/config.json |
| Naves e raridades | config/ships/fleet.json e config/rarities.json |
| Danos e cadência de armas primárias | config/damage/weapons.json |
| Apoio, especiais e críticos | config/damage/secondary.json, abilities.json e critical.json |
| Danos por projétil, contato e laser | config/damage/enemies.json e bosses.json |
| Piloto, habilidades e progressão | config/hero.json, src/core/talents.gd e src/core/profile.gd |
| Setores, recompensas, composição das ondas e inimigos | config/campaign.json e config/enemies.json |
| Efeitos, frequência e atração de power-ups | config/powerups.json |
| Geometria dos inimigos e limites de colisão | src/core/alien_frame.gd e src/combat/hit_geometry.gd |
| Asas da Andorinha e da Lince | src/effects/signature_wings.gd |
| Materiais dos cascos | assets/hull_plating.png, assets/carapace.png e src/effects/plating.gdshader |
| Formação, movimento e combate | src/combat |
| Modelos, efeitos e som | src/effects |
| Hangar, campanha, piloto e HUD | src/ui |

O número da família referencia a posição no catálogo de inimigos. Cada setor tem uma permutação de doze famílias, até três variantes por família e um chefe. Os campos sizes e formations definem quantidades e formatos. Os formatos 0, 1, 2 e 3 correspondem a triângulo, V, triângulo invertido e escalão. A composição é calculada em src/combat/director.gd. O comportamento é definido em src/combat/patterns.gd.

Não reordene entradas de naves sem migrar as seleções já salvas. Os dados do jogador ficam no armazenamento local do Godot. A distribuição não inclui scripts de CI nem dados do usuário.
