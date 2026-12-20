# Vantaris · Status em 20/12/2026

**A execução informada avançou pela exportação do Godot e falhou durante o archive Release.** O script anterior descartou o diagnóstico do Xcode. A causa exata permanece desconhecida. O preset agora usa Apple Development para o archive automático, e o filtro de diagnóstico preserva mensagens selecionadas do Xcode. A nova revisão ainda precisa ser executada no macOS.

## Prioridade desta rodada

O trabalho visual individual cobre a Andorinha, a Lince, as 12 famílias do Cinturão de Íris e o Cérbero. As outras 48 naves continuam modulares e também usam o novo material. Os seis setores mantêm suas formações, inimigos, quantidades e ordem. O Caçador agora retorna ao combate e há limites de voo para evitar sobreposição com o HUD após a entrada.

- **Andorinha** usa asas recortadas, dois canhões de fótons, propulsão azul e feixes com rastro na Ruptura.
- **Lince** tem arcos frontais, emissores de plasma, propulsão verde e ondas concêntricas no Pulso. A primeira vitória contra Cérbero concede a nave a quem ainda não a possui.
- **Inimigos** têm carapaça texturizada, articulações e silhuetas por família. Um anel se contrai antes do disparo. O Cérbero usa três emissores e mantém o aviso do laser.
- **Colisões** usam o movimento relativo durante o passo de física. O núcleo do jogador tem raio de 5 unidades na resolução lógica de 720 × 1560. O raio dos projéteis hostis é 5 e o laser ativo tem largura 36. A aproximação dos inimigos por discos segue o perfil dos apêndices, sem reproduzir cada polígono ou a inclinação da malha.
- **Renderização** usa malhas em cache, um único viewport para os modelos e lotes de efeitos. Há espaço para até 640 projéteis e 384 partículas transitórias. Os tiros hostis e o núcleo ficam acima das partículas, disparos aliados e itens.

## O que existe no projeto

| Área | Implementação | Validação pendente |
| --- | --- | --- |
| Hangar | 50 naves em páginas com até seis cards 3D animados, filtros, detalhe, apoio e cinco melhorias | Conferir montagem, enquadramento, economia e persistência |
| Piloto | Lia Vega e 36 opções em três ramos. Até quatro talentos principais e dois secundários | Conferir pré-requisitos, modificadores e redistribuição |
| Campanha | Mapa de seis setores, prévia do chefe e recompensa por vitória. Cada setor tem cinco ondas de 30 unidades no total e um chefe | Avaliar ritmo, legibilidade e duração |
| Inimigos | Doze famílias, variantes por ciclo, tiros dirigidos, leques e anéis. Chefes têm duas cadências e laser sinalizado | Conferir colisões, áreas de fuga e transição de fases |
| Combate | Disparo automático, cinco armas, três tipos de apoio, cinco especiais, quatro tipos de power-up, áudio sintetizado e vibração no iOS | Avaliar toque, pausa, som e tempo de resposta em aparelho |
| Arte | Retrato, panorama, texturas de blindagem e carapaça. Cascos e apêndices 3D, vidro e luzes pulsantes | Revisar acabamento, oclusão, contraste e ícone definitivo |
| Perfil | Dados locais em user://pilot.json com cópia anterior, recordes, XP e créditos | Conferir recuperação e migração de dados |
| Entrega | Workflow manual, exportação do Godot, Release arm64, assinatura e envio | Revalidar o archive assinado e confirmar o processamento no TestFlight |

O termo “procedural” aqui se refere à montagem das formações, trajetórias de entrada e variantes. O mesmo setor usa a mesma ordem para todos. As famílias se repetem após esgotar o ciclo de doze, com outra variante. A combinação de família e variante não se repete no setor. A mira reativa acompanha a posição do jogador no momento do disparo.

## Perfis anteriores

O carregamento recupera as recompensas dos setores anteriores ao último liberado. Naves que já pertenciam ao jogador conservam seu nível. Os perfis antigos não guardavam uma confirmação de vitória no sexto setor. Nesses casos, pode ser necessário vencê-lo novamente para liberar a Aurora. As novas vitórias ficam registradas separadamente do recorde.

O sistema de talentos conserva o XP, prioriza os dois ramos antigos com maior investimento e procura atributos equivalentes. O limite passou de nove pontos lineares para seis escolhas simultâneas. Os bônus exatos podem mudar. A redistribuição é gratuita. A conversão precisa ser conferida em uma cópia de um perfil antigo antes da distribuição.

## Evidências e limites

- A tela do App Store Connect apresentada pelo proprietário confirma Vantaris, Apple ID 6849933908, idioma pt-BR, Bundle ID e SKU com.rafonso.vantaris.
- O proprietário informou o cadastro dos quatro secrets. Nenhuma credencial foi lida ou usada.
- Leitura dos 12 JSON válida e seis recompensas localizadas no catálogo. Catálogo com 50 IDs e 50 pares de modelo e fuselagem. Distribuição de 15 comuns, 12 incomuns, 10 raras, 7 épicas, 4 lendárias e 2 míticas.
- Sintaxe dos três módulos Node verificada com node --check. O Bash local foi bloqueado ao iniciar. A execução relatada chegou ao archive, sem confirmação de assinatura, processamento pela Apple ou desempenho no aparelho.
- A meta é 60 FPS. Não há medições de desempenho. A geometria é modular. Não há 50 esculturas produzidas individualmente. Os seis setores compartilham um panorama com composições e tonalidades distintas.
- Nesta rodada houve leitura de dados e revisão estática dos caminhos de recursos. Faltam importação no Godot, validação de GDScript e shaders, avaliação visual, jogabilidade e medição de desempenho. Sem instalações, testes automatizados, compilação, commit, push ou publicação.

Veja [próximas implementações](PROXIMAS_IMPLEMENTACOES.md) e o [guia de iOS](docs/IOS-TESTFLIGHT.md).
