# Vantaris · Status em 20/12/2026

**A execução informada avançou pela exportação do Godot e falhou durante o archive Release.** O script anterior descartou o diagnóstico do Xcode. A causa exata permanece desconhecida. O preset agora usa Apple Development para o archive automático, e o filtro de diagnóstico preserva mensagens selecionadas do Xcode. A nova revisão ainda precisa ser executada no macOS.

## O que existe no projeto

| Área | Implementação | Validação pendente |
| --- | --- | --- |
| Hangar | Catálogo de 50 naves, prévia 3D, compra com créditos, seleção de apoio e cinco melhorias | Conferir montagem, enquadramento, economia e persistência |
| Piloto | Lia Vega, retrato, experiência e nove habilidades em Assalto, Defesa e Tecnologia | Conferir pré-requisitos, modificadores e redistribuição |
| Campanha | Seis setores, cada um com cinco ondas de 30 unidades no total e um chefe | Avaliar ritmo, legibilidade e duração |
| Inimigos | Doze famílias, variantes por ciclo, tiros dirigidos, leques e anéis. Chefes têm duas cadências e laser sinalizado | Conferir colisões, áreas de fuga e transição de fases |
| Combate | Disparo automático, cinco armas, três tipos de apoio, cinco especiais, reparos coletáveis, áudio sintetizado e vibração no iOS | Avaliar toque, pausa, som e tempo de resposta em aparelho |
| Arte | Retrato e panorama originais. Cascos modulares com geometria 3D construída em execução, luzes e fundo em camadas | Revisar acabamento, oclusão, contraste e ícone definitivo |
| Perfil | Dados locais em user://pilot.json com cópia anterior, recordes, XP e créditos | Conferir recuperação e migração de dados |
| Entrega | Workflow manual, exportação do Godot, Release arm64, assinatura e envio | Revalidar o archive assinado e confirmar o processamento no TestFlight |

O termo “procedural” aqui se refere à montagem das formações, trajetórias de entrada e variantes. O mesmo setor usa a mesma ordem para todos. As famílias se repetem após esgotar o ciclo de doze, com outra variante. A combinação de família e variante não se repete no setor. A mira reativa acompanha a posição do jogador no momento do disparo.

## Evidências e limites

- A tela do App Store Connect apresentada pelo proprietário confirma Vantaris, Apple ID 6849933908, idioma pt-BR, Bundle ID e SKU com.rafonso.vantaris.
- O proprietário informou o cadastro dos quatro secrets. Nenhuma credencial foi lida ou usada.
- Leitura dos JSON válida. Catálogo com 50 IDs e 50 pares de modelo e fuselagem. Distribuição de 15 comuns, 12 incomuns, 10 raras, 7 épicas, 4 lendárias e 2 míticas.
- Sintaxe dos três módulos Node verificada com node --check. O Bash local foi bloqueado ao iniciar. A execução relatada chegou ao archive, sem confirmação de assinatura, processamento pela Apple ou desempenho no aparelho.
- A meta é 60 FPS. Não há medições de desempenho. A geometria é modular. Não há 50 esculturas produzidas individualmente. Os seis setores compartilham um panorama com composições e tonalidades distintas.
- Sem instalações, testes automatizados, compilação, commit, push ou publicação nesta rodada.

Veja [próximas implementações](PROXIMAS_IMPLEMENTACOES.md) e o [guia de iOS](docs/IOS-TESTFLIGHT.md).
