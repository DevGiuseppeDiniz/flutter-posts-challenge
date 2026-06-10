# Mural de posts

Aplicativo desenvolvido para um teste técnico Flutter. Ele consulta posts do
JSONPlaceholder, permite publicar um novo item, mantém os dados em cache e
oferece uma tela de detalhes.

## Funcionalidades

- Listagem via `GET /posts`.
- Cadastro validado via `POST /posts`.
- Atualização por gesto ou botão.
- Cache local com carregamento imediato e funcionamento offline.
- Preservação de posts criados no dispositivo.
- Tela de detalhes.
- Material 3, tema claro/escuro e interface em PT-BR.
- Testes unitários e de widgets.
- CI para análise, testes e builds Android/iOS.

## Tecnologias

- Flutter 3.44.1 e Dart 3.12.1
- Riverpod
- Dio
- `json_serializable`
- Hive CE
- go_router
- Mocktail

## Como executar

```bash
flutter pub get
dart run build_runner build
flutter run
```

Os arquivos `*.g.dart` estão versionados para que o projeto compile sem exigir
geração de código no primeiro uso.

## Validação

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

O build iOS exige macOS com Xcode:

```bash
flutter build ios --debug --no-codesign
```

## Arquitetura

O código está organizado por funcionalidade e separado em três camadas:

```text
lib/
  core/
  features/posts/
    data/
    domain/
    presentation/
```

- **Domain:** entidade e contrato do repositório.
- **Data:** DTOs, Dio, Hive CE e implementação do repositório.
- **Presentation:** controllers Riverpod, páginas, widgets e validações.

As dependências externas ficam atrás de interfaces, permitindo testes sem rede
ou armazenamento real.

## Estratégia de cache

Ao abrir o aplicativo, o cache é exibido imediatamente. Em seguida, uma
atualização consulta a API. Posts remotos são substituídos pela resposta atual,
enquanto posts criados localmente permanecem no topo.

O JSONPlaceholder simula cadastros e normalmente devolve o mesmo ID para novos
posts. Por isso, cada cadastro recebe um identificador local baseado em
timestamp (`local:<microssegundos>`). Posts da API usam `remote:<id>`.

## Decisões e limitações

- O cadastro só é adicionado após sucesso do `POST`.
- Falhas mantêm o formulário preenchido para nova tentativa.
- O cache utiliza mapas JSON no Hive, evitando adaptadores específicos sem
  perder a serialização tipada na fronteira da API.
- Edição, exclusão, autenticação e backend próprio não fazem parte do escopo.
- A API não persiste os posts; a permanência dos cadastros é local.
