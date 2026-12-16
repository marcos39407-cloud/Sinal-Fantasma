# Sinal Fantasma

Site de analog horror e creepypasta em português, com visual de fita VHS e TV de tubo.

Página única em HTML, CSS e JavaScript puro, sem dependências nem build. As fontes (VT323 e Courier Prime) vêm do Google Fonts.

## Como usar

Abra o `index.html` no navegador.

## Categorias

O site tem três categorias: **Analog horror**, **Creepypasta** e **Comunidade**. Os botões da seção Categorias filtram a página. Cada seção diz a qual categoria pertence pelo atributo `data-cat` (`analog-horror`, `creepypasta` ou `comunidade`).

## Imagens das fichas

As imagens das fichas ficam dentro do próprio `index.html` (em base64), então só esse arquivo precisa ir para o GitHub. Para trocar uma imagem, peça para converter a nova e substituir o `src` da ficha.

## Painel do desenvolvedor (adicionar imagens)

O site tem um painel escondido para adicionar imagens sem mexer no código.

1. Abra o site com `#dev` no fim do endereço (ex.: `https://SEU-USUARIO.github.io/NOME-DO-REPO/#dev`). No computador, também abre com Ctrl+Shift+D.
2. Escolha onde a imagem vai: trocar a imagem principal de uma ficha, adicionar à galeria de uma ficha, colocar numa fita de analog horror ou criar um post no mural.
3. Escolha a imagem, escreva a legenda e aperte ADICIONAR. Dá pra adicionar várias de uma vez.
4. Aperte BAIXAR INDEX.HTML e suba esse arquivo no GitHub no lugar do antigo.

O painel não muda o site sozinho. Mesmo que um visitante descubra o `#dev`, ele só consegue baixar uma cópia para o próprio aparelho. Só quem tem acesso ao repositório no GitHub consegue publicar.

## Comunidade

- **Publicar um relato no mural:** no `index.html`, procure `PARA PUBLICAR UM RELATO`. Tem um modelo pronto ali. Copie, cole logo abaixo do comentário e troque os textos.
- **Receber relatos por e-mail:** no final do `index.html`, troque `var EMAIL_ENVIO = '';` pelo e-mail que vai receber os envios. Se ficar vazio, o botão só copia o relato para a pessoa mandar para os ADMs.

## Publicar no GitHub Pages

1. Envie os arquivos para um repositório no GitHub.
2. Vá em Settings > Pages.
3. Em Source, escolha a branch `main` e a pasta `/ (root)`.
4. Salve. O site fica em `https://SEU-USUARIO.github.io/NOME-DO-REPO/`.

Todo o conteúdo é ficção original.
