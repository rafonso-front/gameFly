# Vantaris no TestFlight

| Item | Valor |
| --- | --- |
| Repositório | [rafonso-front/gameFly](https://github.com/rafonso-front/gameFly) |
| App | [Vantaris · 6849933908](https://appstoreconnect.apple.com/apps/6849933908) |
| Bundle ID e SKU | com.rafonso.vantaris |
| Idioma principal | Português (Brasil) |
| Versão comercial | project.godot → application → config/version |
| Configuração do runner | scripts/ios/config.json |
| Plataforma | iPhone arm64 em orientação vertical, iOS 15 ou superior |

## 1. Apple Developer e App Store Connect

O proprietário já fez o cadastro. Não crie outro aplicativo. Os passos abaixo documentam a configuração.

1. Em [Identificadores](https://developer.apple.com/account/resources/identifiers/list), selecione a equipe correta. No primeiro cadastro, use **+ → App IDs → App → Explicit** com o nome Vantaris e o Bundle ID acima. Não solicite serviços extras sem integração correspondente.
2. Em [Apps](https://appstoreconnect.apple.com/apps), use **+ → Novo App** para iOS. Selecione o identificador, preencha o nome, o SKU e o idioma da tabela e limite o acesso à equipe responsável. Confira a situação dos contratos. Categorias sugeridas para o cadastro comercial são Jogos, Ação e Arcade.
3. Em **Usuários e Acesso → Integrações → API do App Store Connect**, use uma chave de equipe. Verifique a autorização para enviar builds, acessar Identifiers, criar perfis e assinar para distribuição. O acesso para upload isolado pode não permitir a gestão dos certificados. Confira com o administrador a permissão de uso de certificados de distribuição gerenciados pela Apple.
4. Confira o Team ID em [Membership details](https://developer.apple.com/account/). Esse valor difere do ID numérico do app e do Issuer ID.

## 2. GitHub Actions Secrets

Em [Settings → Secrets and variables → Actions](https://github.com/rafonso-front/gameFly/settings/secrets/actions), crie ou atualize os secrets do repositório. Os quatro já foram informados como cadastrados.

| Nome | Valor |
| --- | --- |
| ASC_KEY_ID | Key ID da chave de equipe |
| ASC_ISSUER_ID | Issuer ID da equipe |
| ASC_PRIVATE_KEY | Conteúdo literal completo do .p8, com cabeçalho, linhas reais e rodapé. Sem aspas ou conversão para Base64 |
| APPLE_TEAM_ID | Identificador da equipe Apple Developer com dez caracteres |

Guarde a chave original em local seguro. A Apple permite um download por chave. Não coloque esses valores em arquivos locais, logs, prints, issues ou no chat. Restrinja as permissões de alteração da branch e do workflow. Revise as alterações antes de autorizar o uso dos secrets.

## 3. Operação manual

O workflow deve estar na branch padrão. O proprietário faz todas as operações de Git. Em [Actions → Vantaris · iOS e TestFlight](https://github.com/rafonso-front/gameFly/actions/workflows/ios-testflight.yml), selecione **Run workflow**, branch **master**, escolha uma única operação e confirme. Outras branches serão ignoradas. Não há gatilho por push, tag ou PR.

| Operação | Resultado esperado |
| --- | --- |
| compilar | Prepara o Godot, gera Xcode e compila Release para iPhone genérico sem assinatura. Verifica arm64, identificador e versões. Não usa secrets da Apple |
| registrar-bundle-id | Consulta a API com JWT de cinco minutos. Caso não encontre o identificador, tenta criar e reconsulta se houver conflito. Opcional para Vantaris |
| enviar-testflight | Executa a preparação do zero, cria arquivo assinado e envia pelo Xcode ao App Store Connect. Não envia para revisão da App Store |

Comece por **compilar**. A operação de envio é independente. Antes da distribuição, confira se a versão pretendida está em project.godot. Use a mesma versão comercial para sucessivas builds de uma versão. O job exclusivo calcula o número de build com três componentes, a partir de intervalos de dez segundos desde 01/01/2026 UTC. A espera de dez segundos mantém o intervalo reservado. A ordenação pressupõe relógios sincronizados e distribuição por este workflow. Se houver uploads externos, compare previamente com a maior build existente.

As dependências são baixadas apenas quando o workflow é iniciado. O runner macos-26 usa Xcode 26.6, SDK iphoneos26.5 e Godot 4.6.3 com template iOS correspondente. Verifique a [imagem do runner](https://github.com/actions/runner-images/blob/main/images/macos/macos-26-Readme.md) e os [requisitos Apple](https://developer.apple.com/support/upcoming-requirements/) antes de atualizar scripts/ios/config.json. O cache contém somente os arquivos de distribuição do Godot. A integridade é conferida com o digest da versão oficial mesmo quando há acerto de cache.

A cópia do jogo e o preset de exportação são montados em RUNNER_TEMP. O Team ID fictício do preset serve apenas para gerar o projeto sem secrets. A assinatura real usa DEVELOPMENT_TEAM, CODE_SIGN_STYLE=Automatic e -allowProvisioningUpdates. A chave fica em arquivo temporário com umask 077. A exportação usa app-store-connect e upload, com ajuste automático de versão desativado. Nenhum arquivo de assinatura ou archive é publicado como artefato. A limpeza roda na saída e em um passo always() do runner hospedado.

O preset usa Apple Development durante o archive automático em Release. Na exportação, o Xcode seleciona a assinatura de distribuição para o App Store Connect. O comando compilar não exercita o caminho de assinatura.

## 4. Depois do upload

1. Abra [TestFlight](https://appstoreconnect.apple.com/apps/6849933908/testflight/ios) e acompanhe o processamento. Upload concluído não confirma o processamento ou a liberação aos testadores.
2. Revise a conformidade de exportação. O código de jogo atual usa JSON local e não implementa criptografia própria. A autenticação JWT existe somente no runner. Ainda é necessário analisar o template nativo, as bibliotecas integradas e futuras dependências. Por isso o script deixa ITSAppUsesNonExemptEncryption ausente. Responda ao questionário da Apple conforme o binário efetivo. Só declare NO se todo uso for inexistente ou isento. Para uso não isento, siga os requisitos de documentação e código de conformidade indicados pela Apple.
3. Verifique mensagens de processamento, privacidade e contratos. Adicione a build a um grupo de testes internos e convide os participantes. A distribuição externa pode exigir revisão beta.
4. Abra a build no iPhone pelo TestFlight e confira o setor inicial, a nave equipada e as habilidades. Nenhum passo publica o app na loja.

## 5. Diagnóstico

- **Preset iOS recusado sem motivo após first_scan_filesystem** — o [exportador Apple do Godot 4.6.3](https://github.com/godotengine/godot/blob/4.6.3-stable/editor/export/editor_export_platform_apple_embedded.cpp) exige a importação ETC2/ASTC. Mantenha `textures/vram_compression/import_etc2_astc=true` na seção `[rendering]` de `project.godot` antes da importação. Execute **Run workflow → compilar** na revisão corrigida.
- **Workflow ausente** — confira se o arquivo está na branch padrão e se Actions está habilitado.
- **Falha antes do Xcode** — confira o digest oficial, disponibilidade da API do GitHub, versão do editor, caminho do template e mensagens de importação.
- **Archive ou exportação falhou** — procure as primeiras linhas com `[Xcode]` antes do código de saída. O filtro seleciona até 24 mensagens distintas, remove identificadores e descarta linhas que possam conter credenciais. A saída bruta não é publicada. O código de saída sozinho não identifica a causa.
- **Conflito de assinatura** — confira a identidade de Release no preset gerado e o modo automático. Só revise acessos da equipe ou perfis se a mensagem indicar um problema de provisionamento. Não há fallback para P12 ou conta pessoal no workflow.
- **Upload recusado** — confira a versão, o Bundle ID, os contratos, as notificações Apple e o ícone. Os logs brutos da assinatura são privados e descartados.
- **Build em processamento** — aguarde o resultado em TestFlight antes de reenviar. Verifique eventual pendência de conformidade.

## Referências

[Exportação de iOS no Godot](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_ios.html) · [Licença MIT](https://godotengine.org/license/) · [Chaves da API Apple](https://developer.apple.com/help/app-store-connect/get-started/app-store-connect-api/) · [Conformidade](https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/)

O Godot não exige ativação de licença no runner. A tela de informações do hangar inclui a licença e os avisos de terceiros fornecidos pelo motor. Confira os avisos da versão efetivamente distribuída.
