# Validação e Normalização de Dados – COBOL

## Visão Geral

Este projeto implementa um processo de validação e normalização de dados usando COBOL.
O programa lê registros brutos de um arquivo, aplica regras de verificação campo a campo e, se estiverem corretos, normaliza os valores e grava no arquivo final. Registros inválidos são registrados em um relatório de erros.

## Funcionalidades

* **Leitura de dados brutos** a partir de `RAW_DATA.DAT`
* **Validação de campos**:

  * ID deve ser numérico
  * Data de nascimento no formato `YYYYMMDD` e válida
  * Salário numérico
  * Email com `@` e `.`
* **Normalização**: converte campos para formatos corretos (ex.: salário em decimal)
* **Separação de saídas**:

  * `VALID_DATA.DAT` – registros válidos e normalizados
  * `ERROR_REPORT.RPT` – registros com erros e mensagens correspondentes
* **Relatório de erros** com detalhes de cada falha de validação

## Estrutura de Arquivos

* `DATAVAL.COB` – Código-fonte do programa
* `RAW_DATA.DAT` – Dados brutos de entrada
* `VALID_DATA.DAT` – Registros válidos processados
* `ERROR_REPORT.RPT` – Relatório de erros

## Formato do arquivo de entrada (`RAW_DATA.DAT`)

* Posições 1–10: ID
* Posições 11–40: Nome
* Posições 41–48: Data de nascimento (`YYYYMMDD`)
* Posições 49–58: Salário (2 casas decimais implícitas)
* Posições 59–98: Email

## Como Executar

**Pré-requisito:** compilador COBOL (ex.: GnuCOBOL)

1. Acesse a pasta do projeto:

   ```bash
   cd cobol_projects/data_validation
   ```
2. Crie o arquivo `RAW_DATA.DAT` no formato acima.
3. Compile:

   ```bash
   cobc -x DATAVAL.COB
   ```
4. Execute:

   ```bash
   ./DATAVAL
   ```
5. Confira as saídas:

   * `VALID_DATA.DAT`
   * `ERROR_REPORT.RPT`

## Habilidades demonstradas

* Regras de validação para integridade de dados
* Normalização de formatos brutos
* Manipulação de strings (`STRING`/`UNSTRING`)
* Tratamento e registro de erros
* Processamento de arquivos sequenciais
* Controle de fluxo com `IF` e `EVALUATE`
