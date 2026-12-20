# Vantaris · Próximas implementações

## 1. Confirmar o ciclo completo

- Após autorização, abrir o projeto no Godot 4.6.3, conferir erros de importação e percorrer hangar, habilidades, mapa, combate, pausa e resultado.
- Depois que o proprietário enviar os arquivos ao GitHub, executar manualmente compilar. Conferir a versão real do Xcode e do SDK, o template, o esquema exportado, o executável arm64 e a inclusão das configurações JSON.
- Validar perfis, assinatura, licenças de terceiros, privacidade e criptografia. Executar enviar-testflight somente quando autorizado. Verificar no iPhone o tempo de carga, a área segura, a resposta ao toque, o consumo de memória e o custo por quadro.

## 2. Combate e fases

- Revisar distâncias entre projéteis e duração dos avisos. Toda barragem precisa oferecer ao menos uma rota de fuga compatível com a nave mais lenta.
- Ampliar as famílias para reduzir repetições entre setores. Criar componentes de chefes destrutíveis e sequências próprias de combate para cada chefe.
- Separar a câmera de voo da velocidade de entrada dos esquadrões. Variar as camadas do cenário com marcos fixos por setor. Preservar a mesma missão para todos os jogadores.
- Ajustar duração, recompensa, vidas e dificuldade depois de observar as partidas. Medir a taxa de acerto de cada arma e a utilidade de cada ramo da piloto.

## 3. Arte, áudio e desempenho

- Refinar individualmente silhuetas, motores e materiais. Diferenciar drones por equipamento e revisar o ícone, hoje baseado no retrato da piloto.
- Produzir paisagens próprias para cada setor, trilha e efeitos sonoros finais. Avaliar partículas na GPU e iluminação de impacto.
- Medir o custo do viewport 3D e da camada de tiros em ondas densas. Ajustar resolução e instanciamento com base nas medições. Orçamento de 16,67 ms por quadro para 60 FPS.

## 4. Decisões futuras

Sobrevivência, desafios diários, classificações online, sincronização entre aparelhos e outros pilotos precisam de definição de escopo. Nenhum serviço de rede, compra real, anúncio ou conta de jogador foi integrado.

## Referências de direção

- [Sky Raptor](https://play.google.com/store/apps/details?id=com.skyraptor.spaceshooter) inspirou a combinação de nave principal, suporte e progressão.
- [Phoenix 2](https://play.google.com/store/apps/details?id=com.firigames.phoenix2) e o [vídeo de combate](https://www.youtube.com/watch?v=ER_og6625Ic) orientaram o estudo de grupos, linhas de tiro e espaços de esquiva. O vídeo não demonstra o algoritmo usado pelo produto original.

Os nomes internos de personagens, naves e setores, os números do balanceamento e a direção de arte inicial são propostas para revisão.
