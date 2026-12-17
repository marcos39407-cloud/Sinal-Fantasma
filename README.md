# Sinal Fantasma

Site de analog horror e creepypasta em português, com visual de fita VHS e TV de tubo.

Página única em HTML, CSS e JavaScript puro, sem build. As fontes (VT323 e Courier Prime) vêm do Google Fonts. As contas usam o Supabase, carregado pelo jsDelivr.

## Como usar

Abra o `index.html` no navegador. Só esse arquivo precisa ir para o GitHub. O `supabase.sql` vai para o Supabase, não para o GitHub.

## Tela de carregamento (V2.1)

Toda vez que alguém entra no site, aparece uma tela de chiado com o botão **INSERIR FITA**. Ao clicar, uma barra carrega em 4 segundos e o site abre. Para mudar o tempo, procure `var DURACAO = 4000;` no `index.html` (o valor é em milissegundos). As mensagens da barra ficam logo abaixo, em `var MSGS`.

## Categorias

O site tem três categorias: **Analog horror**, **Creepypasta** e **Comunidade**. Os botões da seção Categorias filtram a página. Cada seção diz a qual categoria pertence pelo atributo `data-cat` (`analog-horror`, `creepypasta` ou `comunidade`).

## Imagens das fichas

As imagens das fichas ficam dentro do próprio `index.html` (em base64), quebradas em linhas curtas para nenhum editor cortar. Por isso, só esse arquivo precisa ir para o GitHub.

## Ligar as contas (Supabase)

Faça isso uma vez só. Enquanto não fizer, o site funciona normal, mas o botão ENTRAR avisa que as contas estão desligadas, e a Rádio fica fora do ar.

1. Crie uma conta em supabase.com e um projeto novo. O plano grátis serve.
2. No projeto, abra **SQL Editor > New query**, cole todo o `supabase.sql` e aperte **Run**.
3. Clique em **Connect** no topo do painel (ou abra **Project Settings > API Keys**) e copie a **Project URL** e a **publishable key** (começa com `sb_publishable_`). Nunca use a chave secret (`sb_secret_`) no site.
4. No `index.html`, procure `var SUPABASE_URL = '';` e `var SUPABASE_KEY = '';` e cole os dois entre as aspas. A publishable key pode ficar no site: quem protege os dados são as regras do `supabase.sql`.
5. Em **Authentication > URL Configuration**, coloque o endereço do seu site em **Site URL** e também em **Redirect URLs** (ex.: `https://SEU-USUARIO.github.io/NOME-DO-REPO/`).
6. Suba o `index.html` no GitHub, entre no site e crie a sua conta.
7. Volte no SQL Editor e rode a linha que está no fim do `supabase.sql`, com o seu e-mail. Assim você vira **Desenvolvedor**.

### Login com Google

1. No Google Cloud Console, crie um "ID do cliente OAuth" do tipo **Aplicativo da Web**.
2. Em "URIs de redirecionamento autorizados", coloque `https://SEU-PROJETO.supabase.co/auth/v1/callback`. Esse endereço aparece no Supabase em Authentication > Providers > Google.
3. Cole o Client ID e o Client Secret no Supabase, em **Authentication > Providers > Google**, e ative.

## Patentes

| Patente | Quem dá | O que pode |
|---|---|---|
| Membro | Automática para quem cria conta | Postar relatos (vão para a fila), denunciar |
| Veterano | ADM ou desenvolvedor | O mesmo que membro, com o selo de veterano |
| ADM | Só o desenvolvedor | Aprovar relatos, ver denúncias, apagar posts, dar veterano, banir membros e veteranos, colocar músicas na rádio e vídeos na TV |
| Desenvolvedor | Só pelo SQL | Tudo do ADM, mais dar ADM e banir ADMs |

As patentes são mudadas no **Painel de moderação** (aba Membros e patentes), que aparece no fim da Comunidade para ADM e desenvolvedor.

## Regras e denúncias

As regras ficam numeradas na Comunidade, e quem cria conta precisa aceitá-las. Todo post do mural tem o botão **DENUNCIAR**, onde a pessoa escolhe a regra quebrada. Cada pessoa só denuncia o mesmo post uma vez. As denúncias aparecem no Painel de moderação, onde dá para apagar o relato, banir o autor ou descartar a denúncia. Quem é banido não posta nem denuncia.

## Rádio Fantasma

O botão ♪ no topo abre a rádio. Qualquer visitante ouve. ADM e desenvolvedor veem um formulário para adicionar músicas (até 20 MB) e um botão TIRAR em cada faixa. Use só músicas que vocês têm direito de usar.

## TV do sintonizador

ADM e desenvolvedor veem o **Controle da TV** ao lado do sintonizador. Membros, veteranos e visitantes não veem e não conseguem colocar vídeos (o Supabase bloqueia, mesmo que alguém tente pelo código). Lá ele escolhe um canal, cola um link do YouTube ou envia um vídeo (até 50 MB) e aperta COLOCAR NO AR. Quem sintonizar aquele canal vê o vídeo. Os canais com vídeo aparecem na lista "Canais com vídeo". Os canais 00, 13, 27, 47, 66 e 99 são das mensagens secretas e não recebem vídeo.

## Painel do desenvolvedor (sem servidor)

Funciona mesmo sem o Supabase. Ele gera um `index.html` novo com as mudanças já dentro.

1. Abra o site com `#dev` no fim do endereço (ex.: `https://SEU-USUARIO.github.io/NOME-DO-REPO/#dev`). No computador, também abre com Ctrl+Shift+D.
2. Escolha o que fazer: trocar a imagem principal de uma ficha, adicionar à galeria de uma ficha, colocar imagem numa fita, criar um post fixo no mural ou colocar um vídeo do YouTube num canal da TV.
3. Aperte ADICIONAR. Dá para fazer várias mudanças de uma vez.
4. Aperte BAIXAR INDEX.HTML e suba esse arquivo no GitHub no lugar do antigo.

Mesmo que um visitante descubra o `#dev`, ele só consegue baixar uma cópia para o próprio aparelho. Só quem tem acesso ao repositório publica.

## Comunidade sem conta

Sem conta, o formulário só copia o relato para a pessoa mandar aos ADMs. Para receber por e-mail, troque `var EMAIL_ENVIO = '';` pelo e-mail que vai receber os envios.

## Publicar no GitHub Pages

1. Envie o `index.html` e o `README.md` para um repositório no GitHub.
2. Vá em Settings > Pages.
3. Em Source, escolha a branch `main` e a pasta `/ (root)`.
4. Salve. O site fica em `https://SEU-USUARIO.github.io/NOME-DO-REPO/`.

Todo o conteúdo é ficção original.
