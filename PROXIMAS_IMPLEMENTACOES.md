# Vantaris · Próximas implementações

## 1. Validar o Cinturão de Íris antes de ampliar o jogo

- Conferir Andorinha e Lince nos cards, no detalhe e em combate. Observar textura, reflexos, aliasing, orientação dos propulsores, posição das armas e contraste em tela pequena.
- Conferir a Sobrecarga aos 2 segundos. Acompanhar os demais itens a cada cinco abates, o indicador no HUD, o alcance da atração e a duração dos efeitos.
- Passar perto dos tiros pelas asas e pelo núcleo. Conferir movimentos rápidos, ataques durante entradas laterais, garras, pontas de asas, acerto nos três emissores do Cérbero e transição entre aviso e dano do laser.
- Comparar a visibilidade das 12 famílias e variantes nas cinco ondas. Rever o retorno do Caçador, a terceira e a quarta formações e a separação de projéteis durante Ruptura e Pulso.
- Confirmar a entrega da Lince na vitória, a preservação de melhorias antigas e a repetição do setor sem duplicar o prêmio. Verificar os três filtros, a última página e o retorno do detalhe à grade.
- Conferir a migração de um perfil antigo, troca de ramos, limite secundário, redistribuição e recarga dos talentos. Avaliar o efeito dos novos bônus antes de fazer ajustes de dificuldade.

## 2. Confirmar o ciclo completo

- Após autorização, abrir o projeto no Godot 4.6.3, conferir erros de importação e percorrer hangar, habilidades, mapa, combate, pausa e resultado.
- Depois que o proprietário enviar os arquivos ao GitHub, executar manualmente compilar. Conferir a versão real do Xcode e do SDK, o template, o esquema exportado, o executável arm64 e a inclusão das configurações JSON.
- Validar perfis, assinatura, licenças de terceiros, privacidade e criptografia. Executar enviar-testflight somente quando autorizado. Verificar no iPhone o tempo de carga, a área segura, a resposta ao toque, o consumo de memória e o custo por quadro.

## 3. Combate e fases após aprovação da jogabilidade

- Revisar distâncias entre projéteis e duração dos avisos. Toda barragem precisa oferecer ao menos uma rota de fuga compatível com a nave mais lenta.
- Ampliar as famílias para reduzir repetições entre setores. Criar componentes de chefes destrutíveis e sequências próprias de combate para cada chefe.
- Separar a câmera de voo da velocidade de entrada dos esquadrões. Variar as camadas do cenário com marcos fixos por setor. Preservar a mesma missão para todos os jogadores.
- Ajustar duração, recompensa, vidas e dificuldade depois de observar as partidas. Medir a taxa de acerto de cada arma e a utilidade de cada ramo da piloto.

## 4. Arte, áudio e desempenho

- Depois da revisão da dupla inicial, refinar individualmente as outras 48 naves. Diferenciar drones por equipamento e revisar o ícone, hoje baseado no retrato da piloto.
- Produzir paisagens próprias para cada setor, trilha e efeitos sonoros finais. Medir o custo dos lotes de partículas e dos clarões de impacto.
- Medir o custo do viewport 3D e da camada de tiros em ondas densas. Ajustar resolução e instanciamento com base nas medições. Orçamento de 16,67 ms por quadro para 60 FPS.

## 5. Decisões futuras

Sobrevivência, desafios diários, classificações online, sincronização entre aparelhos e outros pilotos precisam de definição de escopo. Nenhum serviço de rede, compra real, anúncio ou conta de jogador foi integrado.

## Referências de direção

- [Sky Raptor](https://play.google.com/store/apps/details?id=com.skyraptor.spaceshooter) inspirou a combinação de nave principal, suporte e progressão.
- [Phoenix 2](https://play.google.com/store/apps/details?id=com.firigames.phoenix2) e o [vídeo de combate](https://www.youtube.com/watch?v=ER_og6625Ic) orientaram o estudo de grupos, linhas de tiro e espaços de esquiva. O vídeo não demonstra o algoritmo usado pelo produto original.

Os nomes internos de personagens, naves e setores, os números do balanceamento e a direção de arte inicial são propostas para revisão.
