<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — controle do Sony WH-1000XM6 no Mac">
</picture>

<div align="center">

**[Baixar para Mac](https://kennardy.github.io/xmdial/pt-BR/#install)** · [Site](https://kennardy.github.io/xmdial/pt-BR/) · [Guias](https://kennardy.github.io/xmdial/pt-BR/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; **Português (Brasil)**&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — controle do Sony WH-1000XM6 no Mac

**Ajuste o fone sem pegar o celular.** O XMDial é um app gratuito para a barra de menus do macOS. Ative o cancelamento de ruído, regule o som ambiente, ajuste o equalizador de dez bandas e escolha a fonte de áudio com o Multipoint.

**O volume muda, mas dois toques no lado direito do fone não pausam a música?** O XMDial pode recuperar comandos de reprodução, pausa e troca de faixa que o Mac deixou de receber. Também pode restaurar a pausa automática ao tirar o fone, sem reconectar o Bluetooth. [Como testar a pausa e a troca de faixa](https://kennardy.github.io/xmdial/pt-BR/touch-controls/)

<p align="center">
  <img src="docs/screenshots/pt-BR-home.png" width="328" alt="Ajustes de som na barra de menus do Mac">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/pt-BR-gestures.webp">
    <img src="docs/screenshots/pt-BR-gesture.gif" width="328" alt="O XMDial verifica o toque duplo, envia o comando para reproduzir ou pausar e detecta o gesto de deslizar para a próxima faixa.">
  </picture>
</p>

*Os painéis usam dados de exemplo. O histórico de gestos mostra um toque duplo seguido de um deslize para a frente.*

<details>
<summary>Ver o equalizador, o histórico de reprodução, as fontes Multipoint e o temporizador de desligamento</summary>

<p align="center">
  <img src="site/assets/screens/pt-BR-eq.webp" width="328" alt="XMDial · Equalizador">
  <img src="site/assets/screens/pt-BR-stats.webp" width="328" alt="XMDial · Bateria">
</p>
<p align="center">
  <img src="site/assets/screens/pt-BR-sources.webp" width="328" alt="XMDial · Fontes">
  <img src="site/assets/screens/pt-BR-power.webp" width="328" alt="XMDial · Energia">
</p>

</details>

<details>
<summary>Como usar o rastreamento da cabeça com meu player?</summary>

No macOS 14.2 ou posterior, continue usando seu player habitual. Ative o áudio espacial para todo o Mac ou apenas para alguns apps. Escolha o XM6 como saída estéreo e abra Áudio espacial. Selecione os apps e depois Seguir a cabeça. Olhe para a frente e clique em Centralizar. O modo Fixo funciona sem sensor. Desative o áudio espacial para voltar ao som normal.

Arraste Largura do palco para a direita para afastar L e R. O gráfico mostra o ângulo medido da cabeça. O XMDial antecipa giros constantes para reduzir o atraso do Bluetooth. Ainda pode haver atraso em movimentos bruscos.

O modo Fixo amplia a imagem estéreo e mantém as vozes centralizadas no lugar. O som mono não muda. Agora o rastreamento começa quando o sinal se estabiliza e mantém a calibração em caso de interrupções breves. Acima de 50%, a separação entre os instrumentos fica mais perceptível.

Em “Calibração de áudio”, meça a latência, ajuste o valor manualmente ou escolha “Usar valor do macOS” para apagar o valor salvo. A calibração ajuda a prever os movimentos da cabeça. A latência do Bluetooth continua a mesma.

Inclui avisos e chamadas que você ouve no XM6. Todos os sons dos apps selecionados são processados.

<p align="center">
  <img src="site/assets/screens/pt-BR-spatial.webp" width="328" alt="XMDial · Áudio espacial">
</p>

</details>

Se o XMDial foi útil para você, que tal dar uma estrela ao projeto no [GitHub](https://github.com/kennardy/xmdial)?

## O que verificar antes de instalar

1. Coloque os fones, selecione WH-1000XM6 como saída estéreo e toque uma música no Mac. Se estiver usando Multipoint, confira qual dispositivo está enviando o áudio.
2. Teste a tecla de reprodução e pausa do Mac. Se ela também não funcionar, confira qual reprodutor o macOS está controlando.
3. Se não ouvir um bipe, verifique o [painel sensível ao toque](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) no Sony | Sound Connect. Para a pausa automática, confira o [sensor de uso](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html) e ative a opção de pausar ao tirar os fones.

O XMDial detecta os gestos por um canal separado da Sony. Se houver sinais de que o Mac deixou de receber comandos Bluetooth pelo perfil AVRCP, o XMDial espera um instante antes de intervir para evitar comandos em duplicidade. Durante chamadas, o controle fica suspenso. Falhas no áudio precisam ser investigadas separadamente.

Abra **Gestos** e dê dois toques no fone direito. **Via macOS** indica que o XMDial detectou um comando do sistema. **XMDial** indica que o app enviou o comando. **Nenhum comando enviado** pode aparecer quando o estado do reprodutor é incerto.

## Instalação em um Mac com chip da Apple e macOS 14 ou posterior

<details>
<summary>Novidades da versão 1.1.0</summary>

- No macOS 14.2 ou posterior, continue usando seu player habitual. Ative o áudio espacial para todo o Mac ou apenas para alguns apps.
- Escolha o XM6 como saída estéreo e abra Áudio espacial. Selecione os apps e depois Seguir a cabeça. Olhe para a frente e clique em Centralizar. O modo Fixo funciona sem sensor. Desative o áudio espacial para voltar ao som normal.
- Arraste Largura do palco para a direita para afastar L e R. O gráfico mostra o ângulo medido da cabeça. O XMDial antecipa giros constantes para reduzir o atraso do Bluetooth. Ainda pode haver atraso em movimentos bruscos.
- O modo Fixo amplia a imagem estéreo e mantém as vozes centralizadas no lugar. O som mono não muda. Agora o rastreamento começa quando o sinal se estabiliza e mantém a calibração em caso de interrupções breves. Acima de 50%, a separação entre os instrumentos fica mais perceptível.
- Em “Calibração de áudio”, meça a latência, ajuste o valor manualmente ou escolha “Usar valor do macOS” para apagar o valor salvo. A calibração ajuda a prever os movimentos da cabeça. A latência do Bluetooth continua a mesma.

</details>

1. Baixe `XMDial-1.1.0-macOS-arm64.zip` e o arquivo `.sha256` correspondente em [Releases](https://github.com/kennardy/xmdial/releases). Confira a soma de verificação na pasta de downloads. Se a verificação falhar, interrompa a instalação.

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. Encerre a versão anterior, descompacte o ZIP e mova o app para Aplicativos. O app tem assinatura ad hoc e não foi autenticado pela Apple. Leia as [orientações da Apple](https://support.apple.com/en-us/102445). Respeite os alertas de software malicioso ou arquivo danificado.
3. Permita o acesso ao Bluetooth e clique no ícone dos fones na barra de menus. Mantenha o nome Bluetooth de fábrica. Só é possível controlar o WH-1000XM6. Para outros modelos detectados, há apenas diagnóstico passivo.

## Ajustes dos fones

- Escolha cancelamento de ruído ou som ambiente, destaque as vozes e alterne entre os modos padrão, BGM e cinema. Ajuste Speak-to-Chat, DSEE Extreme e a fonte de áudio no Multipoint.
- Ajuste os graves e as dez bandas do equalizador. Ao salvar, o app substitui o perfil personalizado selecionado nos fones.
- Para desligar os fones de 1 a 1440 minutos após tirá-los, mantenha o Mac ativo e o XMDial conectado. O timer de 15 minutos da Sony funciona sem o Mac. O botão ∞ desativa o desligamento automático nos próprios fones até você reativá-lo.

## Guias

- [Alternativas ao Sony Sound Connect no Mac](https://kennardy.github.io/xmdial/pt-BR/sony-sound-connect-mac/)
- [Ajustar o equalizador e os graves](https://kennardy.github.io/xmdial/pt-BR/equalizer/)
- [Cancelamento de ruído e som ambiente](https://kennardy.github.io/xmdial/pt-BR/noise-cancelling/)
- [Alterar o tempo de desligamento automático](https://kennardy.github.io/xmdial/pt-BR/auto-power-off/)
- [Alternar entre o Mac e o iPhone com Multipoint](https://kennardy.github.io/xmdial/pt-BR/multipoint/)

<a name="privacy"></a>

## Permissões e privacidade

**Áudio espacial** — É preciso permitir o acesso ao áudio do sistema. O som e os dados de movimento ficam só na memória RAM do Mac. O microfone integrado só é usado por cerca de quatro segundos quando você inicia uma medição automática. O XMDial não salva nem envia áudio e nunca usa a câmera. O processamento começa desativado. A lista de apps e a seleção ficam na memória até você sair. Ao escolher um navegador, você inclui as abas dele. Alguns conteúdos protegidos e processos de áudio separados podem não estar disponíveis. Após a calibração, o atraso da saída de áudio é salvo neste Mac para cada par de fones e taxa de amostragem.

A estimativa da autonomia se adapta ao consumo. O XMDial conta o tempo de reprodução no Mac enquanto você usa os fones. Os últimos 30 dias de sessões ficam no Mac, sem os títulos das faixas. O app lê eventos filtrados do Bluetooth e usa a API privada MediaRemote. Confira o relatório em **Ajustes → Diagnóstico** antes de compartilhá-lo. A busca de atualizações no GitHub é manual.

Para evitar comandos duplicados, o XMDial lê os eventos de Bluetooth das últimas seis horas e, em seguida, acompanha os novos eventos em tempo real. O app não salva áudio nem envia telemetria ou relatórios de diagnóstico. Ao buscar atualizações, o GitHub pode ver seu endereço IP. O download e a instalação são manuais.

## Ajude a melhorar o XMDial

Usa outro modelo de fone de ouvido da Sony? Informe o modelo, a versão do firmware e os recursos que você pode testar. Não precisa saber programar.

Aceitamos pull requests para incluir outros modelos, corrigir erros e melhorar a interface, as traduções ou a documentação.

Antes de incorporarmos suas alterações, você precisa autorizar o uso comercial sem participação na receita. [CLA 1.0 (EN)](CLA.md)

[Sugerir um modelo](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [Adicionar um perfil de dispositivo (RU)](docs/adding-device-support.md) · [Como contribuir (EN)](.github/CONTRIBUTING.md)

## Compilação com Xcode Command Line Tools, Swift 6.1 ou posterior e Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

Projeto independente da Sony, gratuito para uso pessoal e profissional. A

## Licença e termos de contribuição

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

Esta versão é gratuita para uso pessoal e profissional. Você pode distribuir versões modificadas gratuitamente, com o código-fonte completo, os créditos e as mesmas condições. A venda, o acesso pago, a inclusão em outros produtos e as versões de código fechado exigem autorização específica por escrito.

Com o CLA, você mantém seus direitos autorais e permite que o criador do XMDial use sua contribuição em versões de código fechado, recursos pagos e assinaturas. O acordo não prevê royalties nem participação na receita.

Este é um resumo. Prevalecem os textos completos em inglês.

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
