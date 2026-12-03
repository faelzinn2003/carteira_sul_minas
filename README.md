# Carteira Sul-Minas

Aplicativo desenvolvido em **Flutter** para acompanhar posições de ações e FIIs, consultar a cotação **USD-BRL** e manter o controle da carteira mesmo quando a conexão oscila ou cai.

O projeto foi construído como trabalho final da disciplina de Desenvolvimento Mobile II (**4 desisla**), unindo organização de código em **MVVM** com `ChangeNotifier`, autenticação e banco na nuvem com Firebase, além de persistência local para não deixar o usuário na mão sem internet.

---

## O que o app faz

- **Autenticação de usuário:** login e cadastro via **Firebase Authentication**, garantindo que cada pessoa acesse apenas os próprios dados.
- **Gestão da carteira (CRUD):** criação, visualização, edição e remoção de posições de ativos na coleção `/positions/{positionId}` no **Cloud Firestore**, com regra de segurança (`firestore.rules`) restringindo o acesso ao `ownerId` autenticado.
- **Cotação USD-BRL:** consulta de câmbio atualizada via requisição HTTP (`http`) para apoiar a leitura dos valores da carteira.
- **Cache local e resiliência offline:** uso de `SharedPreferences` para armazenar dados localmente e manter a experiência fluida quando não há rede disponível.
- **Recurso nativo:** integração com `image_picker` para seleção de imagem no dispositivo.

---

## Estrutura e arquitetura

O código segue a organização em camadas no padrão **MVVM** (`ChangeNotifier`), separando estado/regras de apresentação, acesso a dados e serviços externos:

- `lib/` — código principal do aplicativo (modelos, repositórios, serviços de cotação/cache, ViewModels, telas e `main.dart`).
- `test/` — testes automatizados do projeto.
- `android/` — configurações nativas Android (incluindo integração com Firebase e `compileSdk = 37`).
- `firestore.rules` — regras de segurança do Cloud Firestore por `ownerId`.

---

## Como executar o projeto

### Pré-requisitos

- Flutter SDK instalado e configurado no ambiente
- Conta e projeto configurados no Firebase (com Authentication e Cloud Firestore ativos)
- Arquivo `android/app/google-services.json` presente para o build Android

### Passo a passo

1. Clone o repositório e entre na pasta do projeto:
   ```bash
   git clone [https://github.com/faelzinn2003/carteira_sul_minas.git](https://github.com/faelzinn2003/carteira_sul_minas.git)
   cd carteira_sul_minas

Instale as dependências: 
  flutter pub get

Rode a análise estática e os Testes :
  
  flutter analyze
  flutter test

Execute o App em um Emulador ou Android Físico:

flutter run

  


