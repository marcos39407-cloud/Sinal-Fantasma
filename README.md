# Sinal Fantasma

Site de analog horror e creepypasta em português, com visual de fita VHS e TV de tubo.

Página única em HTML, CSS e JavaScript puro, sem build e sem servidor. As fontes (VT323 e Courier Prime) vêm do Google Fonts.

## Como usar

Abra o `index.html` no navegador. Só esse arquivo precisa ir para o GitHub.

## Tela de carregamento (V2.1)

Toda vez que alguém entra no site, aparece uma tela de chiado com o botão **INSERIR FITA**. Ao clicar, uma barra carrega em 4 segundos e o site abre. Para mudar o tempo, procure `var DURACAO = 4000;` no `index.html` (o valor é em milissegundos). As mensagens da barra ficam logo abaixo, em `var MSGS`.

## Música ambiente

Depois da tela de carregamento começa um som ambiente desconfortável: um zumbido grave, chiado de fita, uma batida lenta e uns apitos que aparecem e somem. Ele é gerado pelo próprio navegador, sem arquivo de áudio. No topo do site, os botões **−** e **+** abaixam e aumentam o volume (de MUDO até VOL 10). O site lembra o volume escolhido.

## Áreas

O site tem três áreas: **Analog horror**, **Creepypasta** e **Sintonizador**. Ao entrar, aparece só o início com os cartões. Cada área abre sozinha.

## Imagens das fichas

As imagens das fichas ficam dentro do próprio `index.html` (em base64), quebradas em linhas curtas para nenhum editor cortar. Por isso, só esse arquivo precisa ir para o GitHub.

## TV do sintonizador

Os vídeos dos canais são colocados pelo painel do desenvolvedor (abaixo). Os canais com vídeo aparecem na lista "Canais com vídeo". Os canais 00, 13, 27, 47, 66 e 99 são das mensagens secretas e não recebem vídeo.

## Painel do desenvolvedor (sem servidor)

Ele gera um `index.html` novo com as mudanças já dentro.

1. Abra o site com `#dev` no fim do endereço (ex.: `https://SEU-USUARIO.github.io/NOME-DO-REPO/#dev`). No computador, também abre com Ctrl+Shift+D.
2. Escolha o que fazer: trocar a imagem principal de uma ficha, adicionar à galeria de uma ficha, colocar imagem numa fita, ou colocar um vídeo do YouTube num canal da TV.
3. Aperte ADICIONAR. Dá para fazer várias mudanças de uma vez.
4. Aperte BAIXAR INDEX.HTML e suba esse arquivo no GitHub no lugar do antigo.

Mesmo que um visitante descubra o `#dev`, ele só consegue baixar uma cópia para o próprio aparelho. Só quem tem acesso ao repositório publica.

## Publicar no GitHub Pages

1. Envie o `index.html` para um repositório no GitHub.
2. Vá em Settings > Pages.
3. Em Source, escolha a branch `main` e a pasta `/ (root)`.
4. Salve. O site fica em `https://SEU-USUARIO.github.io/NOME-DO-REPO/`.

Todo o conteúdo é ficção original.
