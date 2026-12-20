# Vantaris

Jogo de combate espacial vertical para iPhone. Projeto em Godot 4.6.3 com GDScript. O desenvolvimento acontece no Windows e a compilação nativa de iOS usa o GitHub Actions.

**Estado atual** — implementação inicial sem validação no editor ou em aparelho. Consulte [STATUS.md](STATUS.md), [próximas implementações](PROXIMAS_IMPLEMENTACOES.md) e o [guia de TestFlight](docs/IOS-TESTFLIGHT.md).

## Controles previstos

Abra project.godot no editor e inicie a cena principal quando autorizado. No hangar, use as setas para navegar, selecione a nave, alterne o equipamento de apoio e distribua pontos em Piloto. Em Campanha, toque em um setor disponível.

- No iPhone, arraste para se mover. O tiro é automático. O centro branco indica a região vulnerável. Use o botão da habilidade quando a recarga terminar.
- No Windows, arraste com o botão esquerdo ou use as setas. Espaço ou Enter ativa o especial. Esc pausa ou volta.
- Colete reparos, evite os tiros vermelhos e saia da zona de aviso antes da descarga do laser. Cada resultado concede créditos e XP conforme a pontuação.

## Onde editar

| Conteúdo | Arquivo ou diretório |
| --- | --- |
| Versão, resolução, renderização e cena de entrada | project.godot |
| Configuração Apple e ferramentas | scripts/ios/config.json |
| Naves e raridades | config/ships/fleet.json e config/rarities.json |
| Danos e cadência de armas primárias | config/damage/weapons.json |
| Apoio, especiais e críticos | config/damage/secondary.json, abilities.json e critical.json |
| Danos por projétil, contato e laser | config/damage/enemies.json e bosses.json |
| Piloto, habilidades e progressão | config/hero.json e src/core/profile.gd |
| Setores, composição das ondas e inimigos | config/campaign.json e config/enemies.json |
| Formação, movimento e combate | src/combat |
| Modelos, efeitos e som | src/effects |
| Hangar, piloto e HUD | src/ui |

O número da família referencia a posição no catálogo de inimigos. Cada setor tem uma permutação de doze famílias, até três variantes por família e um chefe. Os campos sizes e formations definem quantidades e formatos. Os formatos 0, 1, 2 e 3 correspondem a triângulo, V, triângulo invertido e escalão. A composição é calculada em src/combat/director.gd. O comportamento é definido em src/combat/patterns.gd.

Não reordene entradas de naves sem migrar as seleções já salvas. Os dados do jogador ficam no armazenamento local do Godot. A distribuição não inclui scripts de CI nem dados do usuário.
