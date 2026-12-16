# Captação e Prospecção de Projetos Universitários

Projeto desenvolvido para a disciplina de **Banco de Dados I**.

Banco de dados relacional (MySQL 8+) que aproxima as **competências dos docentes de um departamento universitário** das **necessidades da indústria**, apoiando a prospecção de parcerias, a elaboração de propostas e a transferência de conhecimento para o setor produtivo.

---

## Sumário

1. [Contexto (minimundo)](#1-contexto-minimundo)
2. [Regras de negócio](#2-regras-de-negócio)
3. [Modelagem](#3-modelagem)
4. [Estrutura do repositório](#4-estrutura-do-repositório)
5. [Como executar](#5-como-executar)
6. [View](#6-view)
7. [Consultas SQL avançadas (Q1–Q10)](#7-consultas-sql-avançadas-q1q10)
8. [Stored Procedures e Functions](#8-stored-procedures-e-functions)
9. [Observações](#9-observações)
10. [Equipe](#10-equipe)

---

## 1. Contexto (minimundo)

Um departamento universitário deseja um sistema de captação de projetos de **pesquisa, desenvolvimento e inovação (PD&I)**. O sistema mantém informações sobre:

- **Docentes**, suas **expertises** e as **áreas de conhecimento** correspondentes;
- **Projetos acadêmicos** que formam o portfólio de cada docente;
- **Setores industriais**, com seus **desafios e oportunidades**;
- **Empresas** que atuam nesses setores e demonstram interesse nas oportunidades.

Exemplo do fluxo principal: o setor de alimentos identifica a oportunidade de *reduzir perdas na linha de produção*; ela exige **Inteligência Artificial**, **Visão Computacional** e **Engenharia de Processos**; o sistema localiza os docentes com essas expertises, consulta seus portfólios (por exemplo, projetos anteriores de detecção de defeitos) e identifica empresas do setor interessadas em implementar a solução.

```
Setor industrial → Desafio/Oportunidade → Áreas requeridas → Docentes e portfólios → Empresas parceiras
```

### Perguntas que o sistema responde

- Quais docentes têm conhecimento compatível com determinado desafio industrial?
- Quais projetos anteriores compõem o portfólio desses docentes?
- Quais setores apresentam oportunidades compatíveis com as competências do departamento?
- Quais empresas atuam nos setores de uma oportunidade e quais já demonstraram interesse?
- Quais oportunidades ainda não têm docentes compatíveis?
- Quais docentes têm experiência anterior em projetos semelhantes à demanda?

---

## 2. Regras de negócio

| # | Regra |
|---|-------|
| 1 | Um departamento possui diversos docentes. |
| 2–3 | Um docente pode ter várias expertises; uma expertise pode ser compartilhada por vários docentes. Cada expertise se relaciona a áreas de conhecimento. |
| 4–6 | O portfólio do docente é formado pelos projetos que **coordenou** ou **orientou**. Um projeto tem no máximo um coordenador (opcional) e vários orientadores. |
| 7–8 | Setores industriais têm descrição e áreas de atuação, e podem apresentar vários desafios/oportunidades. |
| 9–10 | Cada desafio/oportunidade tem descrição, data de identificação, prioridade e situação, e pode exigir várias áreas de conhecimento. |
| 11–12 | Empresas atuam em um ou mais setores; um setor reúne várias empresas. |
| 13, 15 | Uma oportunidade pode ser compatível com vários docentes (e vice-versa), registrando **grau de aderência** e **justificativa**. |
| 14 | Uma empresa pode demonstrar interesse em uma ou mais oportunidades. |
| 16 | O portfólio dos docentes pode ser consultado para comprovar experiência prévia. |

---

## 3. Modelagem

Os artefatos de modelagem ficam na pasta [`docs/`](docs/):

| Arquivo | Conteúdo |
|---------|----------|
| `Minimundo_ Sistema de Captação e Prospecção de Projetos Universitários (1).pdf` | Descrição do minimundo, regras de negócio, as 10 questões de consulta e as 2 questões de procedures. |
| `Modelo conceitual.png` | Diagrama Entidade-Relacionamento (DER). |
| `Modelo_Logico(img).svg` | Modelo lógico (relacional). |

### 3.1 Modelo conceitual

Entidades e relacionamentos do DER:

| Relacionamento | Entidades | Cardinalidade | Atributos do relacionamento |
|----------------|-----------|---------------|-----------------------------|
| **Possui** | Departamento – Docente | 1:N | — |
| **Apresenta** | Docente – Expertise | N:N | `nível_proficiência` |
| **Abrange** | Expertise – Área | N:N | — |
| **Coordena** | Docente – Projeto | 1:N (coordenador opcional, 0..1) | — |
| **Orienta** | Docente – Projeto | N:N | — |
| **Envolve** | Projeto – Área | N:N | — |
| **Exige** | Desafio/Oportunidade – Área | N:N | — |
| **Possui** | Setor Industrial – Desafio/Oportunidade | 1:N | — |
| **Atua** | Empresa – Setor Industrial | N:N | — |
| **É Compatível com** | Docente – Desafio/Oportunidade | N:N | `grau_aderência`, `justificativa` |
| **Interessa** | Empresa – Desafio/Oportunidade | N:N | `data_interesse`, `observação` |

Atributos multivalorados: palavras-chave de **Área** e **Expertise**, e áreas de atuação de **Setor Industrial**.

### 3.2 Modelo lógico (tabelas)

**Entidades**

| Tabela | Chave primária | Descrição |
|--------|----------------|-----------|
| `departamento` | `id_departamento` | Departamento universitário (nome e sigla). |
| `docente` | `siape` | Professor, com e-mail, currículo resumido e FK para o departamento. |
| `area` | `id_area` | Área de conhecimento. |
| `expertise` | `id_expertise` | Competência específica de um docente. |
| `projeto` | `id_projeto` | Projeto acadêmico; `siape_coordenador` é FK **opcional** (NULL permitido). Situação: `Planejado`, `Em andamento`, `Concluido`, `Cancelado`. |
| `setor_industrial` | `id_setor` | Segmento produtivo (alimentos, energia, automotivo etc.). |
| `desafio_oportunidade` | `id_desafio` | Desafio ou oportunidade de um setor. Prioridade: `Alta`, `Media`, `Baixa`. Situação: `Aberto`, `Em andamento`, `Concluida`, `Cancelada`. |
| `empresa` | `cnpj` | Empresa, com contato e área de atuação. |

**Atributos multivalorados**

| Tabela | Chave primária |
|--------|----------------|
| `area_palavra_chave` | (`id_area`, `palavra_chave`) |
| `expertise_palavra_chave` | (`id_expertise`, `palavra_chave`) |
| `setor_area_atuacao` | (`id_setor`, `area_de_atuacao`) |

**Relacionamentos N:N**

| Tabela | Relacionamento | Atributos próprios |
|--------|----------------|--------------------|
| `docente_expertise` | Apresenta | `nivel_proficiencia` |
| `expertise_area` | Abrange | — |
| `docente_projeto` | Orienta | — |
| `projeto_area` | Envolve | — |
| `desafio_area` | Exige | — |
| `empresa_setor` | Atua | — |
| `docente_desafio` | É compatível com | `grau_aderencia` (DECIMAL 5,2), `justificativa` |
| `empresa_desafio` | Interessa | `data_interesse`, `observacao` |

**Tabela criada pela Procedure 2**

| Tabela | Descrição |
|--------|-----------|
| `relatorio_prospeccao` | Histórico dos relatórios de potencial de parceria (empresa, setor, contagens, pontuação, classificação e data). Possui restrição `UNIQUE (cnpj, id_setor, data_geracao)`. |

---

## 4. Estrutura do repositório

```
.
├── docs/                 # Minimundo (PDF), modelo conceitual (PNG) e modelo lógico (SVG)
├── sql/
│   ├── 01_schema.sql     # DDL: criação do banco e das tabelas
│   └── 02_inserts.sql    # DML: povoamento com dados fictícios
├── view/
│   └── vw_portifolio_docente.sql   # View do portfólio unificado dos docentes
├── dql/
│   ├── Q1 … Q10          # Consultas SQL avançadas
│   ├── Procedure1.sql    # fn_calcular_aderencia + sp_classificar_oportunidades
│   └── Procedure2.sql    # fn_calcular_potencial_empresa + sp_relatorio_potencial_parcerias
├── LICENSE
└── README.md
```

---

## 5. Como executar

**Requisito:** MySQL 8 ou superior.

Execute os scripts **nesta ordem** (as dependências entre eles exigem isso):

```bash
mysql -u <usuario> -p < sql/01_schema.sql      # 1. cria o banco captacao_projetos e as tabelas
mysql -u <usuario> -p < sql/02_inserts.sql     # 2. popula com dados fictícios
mysql -u <usuario> -p < view/vw_portifolio_docente.sql   # 3. cria a view (usada por Q1 e Q3)
```

Depois, as consultas e procedures podem ser rodadas em qualquer ordem:

```bash
mysql -u <usuario> -p captacao_projetos < dql/Q1_Docentes_com_competencias_multidiciplinares.sql
mysql -u <usuario> -p captacao_projetos < dql/Procedure1.sql
mysql -u <usuario> -p captacao_projetos < dql/Procedure2.sql
```

> Os arquivos de procedure usam `DELIMITER //`, que é um comando do cliente `mysql`. Em ferramentas gráficas (Workbench, DBeaver etc.), abra o arquivo e execute o script inteiro.

> **Atenção:** `Procedure1.sql` e `Procedure2.sql` já terminam com uma chamada (`CALL`), então executá-los **grava dados** em `docente_desafio` e `relatorio_prospeccao`, respectivamente.

O povoamento contém dados totalmente fictícios: 3 departamentos, 22 áreas, expertises, setores, empresas, docentes, desafios/oportunidades e projetos, além de todas as tabelas de relacionamento.

---

## 6. View

### `vw_portfolio_docente`
Arquivo: [`view/vw_portifolio_docente.sql`](view/vw_portifolio_docente.sql)

Unifica as duas formas de um docente se relacionar com um projeto, materializando o **portfólio acadêmico** (regra de negócio 4):

```sql
SELECT siape_coordenador AS siape, id_projeto FROM projeto WHERE siape_coordenador IS NOT NULL
UNION
SELECT siape, id_projeto FROM docente_projeto;
```

Retorna pares `(siape, id_projeto)` sem duplicatas, seja o docente coordenador ou orientador. É usada pelas consultas **Q1** e **Q3**.

---

## 7. Consultas SQL avançadas (Q1–Q10)

Todas ficam em [`dql/`](dql/). Resumo do que cada uma resolve e das técnicas empregadas:

### Q1 — Docentes com competências multidisciplinares
**Objetivo:** docentes com expertise em **≥ 3 áreas** distintas e projetos relacionados a **≥ 2 dessas áreas**.
**Retorna:** docente, quantidade de expertises distintas, quantidade de projetos e lista das áreas.
**Técnicas:** múltiplos `JOIN` (inclusive com a view `vw_portfolio_docente`), `GROUP BY`, `HAVING`, `COUNT(DISTINCT)`, `GROUP_CONCAT`. O `JOIN` com `projeto_area` exige que o projeto toque uma das áreas de expertise do docente.

### Q2 — Oportunidades com cobertura completa de competências
**Objetivo:** oportunidades para as quais existe docente com expertise em **todas** as áreas exigidas.
**Retorna:** descrição, setor, quantidade de áreas requeridas e docentes.
**Técnicas:** subconsultas na cláusula `FROM` — uma conta as áreas exigidas por oportunidade, outra conta quantas dessas áreas cada docente cobre. Só passam os casos em que as duas contagens são iguais (divisão relacional).

### Q3 — Docentes com experiência comprovada em oportunidades
**Objetivo:** docentes com compatibilidade registrada que participaram de projeto em alguma área exigida pela oportunidade.
**Retorna:** docente, oportunidade, grau de aderência e títulos dos projetos relacionados.
**Técnicas:** `JOIN` com a view de portfólio, `GROUP_CONCAT(DISTINCT …)` para evitar linhas repetidas, ordenação por aderência.

### Q4 — Empresas interessadas em oportunidades com alta aderência acadêmica
**Objetivo:** empresas interessadas em oportunidades com **≥ 2 docentes** cuja aderência esteja **acima da média** daquela oportunidade.
**Retorna:** empresa, setor, oportunidade, quantidade de docentes e média de aderência.
**Técnicas:** subconsulta **correlacionada** no `WHERE` (média por oportunidade), `GROUP BY`, `HAVING`, `AVG` e `ROUND`.

### Q5 — Oportunidades sem docentes compatíveis
**Objetivo:** oportunidades sem nenhum docente registrado como compatível, que exigem **≥ 2 áreas** e para as quais **existe** ao menos um docente com expertise em alguma área exigida.
**Retorna:** descrição, setor, prioridade e quantidade de áreas requeridas.
**Técnicas:** `NOT EXISTS` (ausência de compatibilidade) combinado com `EXISTS` (existência de docente apto), mais `HAVING` na subconsulta.

### Q6 — Empresas em setores com oportunidades multidisciplinares
**Objetivo:** empresas que atuam em **≥ 2 setores** e têm interesse em oportunidades de setores que possuam algum desafio exigindo **≥ 3 áreas**.
**Retorna:** empresa, quantidade de setores e oportunidades de interesse.
**Técnicas:** subconsulta derivada com `HAVING`, `IN` com subconsulta agrupada, `GROUP_CONCAT`.

### Q7 — Docentes com portfólio acima da média departamental
**Objetivo:** docentes com mais projetos do que a **média do próprio departamento** e expertise em área exigida por oportunidade de **prioridade alta**.
**Retorna:** docente, quantidade de projetos, quantidade de expertises e oportunidades de alta prioridade relacionadas.
**Técnicas:** subconsultas escalares no `SELECT`, subconsulta correlacionada com `AVG` aninhando outra subconsulta no `HAVING`, `GROUP_CONCAT`. Os projetos são contados somando orientações (`docente_projeto`) e coordenações (`projeto.siape_coordenador`).

### Q8 — Oportunidades atendidas por docentes com experiência anterior semelhante
**Objetivo:** oportunidades com ao menos um docente que participou de **projeto anterior** cobrindo **todas** as áreas exigidas.
**Retorna:** oportunidade, docente, quantidade de áreas exigidas e quantidade de áreas com experiência comprovada.
**Técnicas:** subconsultas derivadas, `UNION` para unir coordenadores e orientadores, e tratamento de datas: o campo `periodo` (texto no formato `MM/AAAA a MM/AAAA`) é convertido com `SUBSTRING_INDEX`, `STR_TO_DATE` e `LAST_DAY`, para exigir que o projeto tenha terminado **antes** da `data_identificacao` da oportunidade.

### Q9 — Empresas com interesse em todas as oportunidades de alta prioridade de um setor
**Objetivo:** empresas que demonstraram interesse em **todas** as oportunidades de prioridade `Alta` de pelo menos um setor em que atuam.
**Retorna:** empresa, setor e quantidade de oportunidades de alta prioridade com interesse.
**Técnicas:** divisão relacional — compara `COUNT(DISTINCT)` das oportunidades de interesse com o total de oportunidades de alta prioridade do setor no `HAVING`.

### Q10 — Ranking de docentes para prospecção
**Objetivo:** ranking dos docentes elegíveis (expertise em **≥ 2 áreas**, **≥ 2 projetos**, compatível com oportunidade de prioridade **Alta** e aderência **acima da média do setor**).
**Retorna:** docente, quantidade de expertises, de projetos e de oportunidades compatíveis, e maior grau de aderência.
**Ordenação:** maior aderência → mais projetos (e, como critérios adicionais, mais oportunidades e mais expertises).
**Técnicas:** subconsultas aninhadas e correlacionadas (média de aderência por setor), subconsultas escalares no `SELECT`, `HAVING`, `MAX`.

---

## 8. Stored Procedures e Functions

### Procedure 1 — Classificação de oportunidades
Arquivo: [`dql/Procedure1.sql`](dql/Procedure1.sql)

Automatiza a identificação de oportunidades que podem ser atendidas pelos docentes.

#### `fn_calcular_aderencia(p_siape, p_id_desafio)` → `DECIMAL(5,2)`
Calcula o **percentual de aderência** de um docente a uma oportunidade:

```
aderência = (áreas exigidas em que o docente tem expertise ÷ áreas exigidas) × 100
```

Retorna `0.00` se a oportunidade não exige nenhuma área.

#### `sp_classificar_oportunidades()`
1. **Cursor externo** percorre as oportunidades com situação `Aberto`.
2. Para cada uma, um **cursor interno** percorre todos os docentes.
3. Calcula a aderência com `fn_calcular_aderencia`. Só segue adiante se for **> 0**.
4. Classifica a compatibilidade (estruturas condicionais):

| Aderência | Classe |
|-----------|--------|
| ≥ 80% | Alta |
| ≥ 50% e < 80% | Média |
| < 50% | Baixa |

5. Monta a justificativa no formato `Classificação: <classe> | Áreas em comum: <lista de áreas>`.
6. Faz **upsert** em `docente_desafio`: se o par docente/oportunidade já existe, **atualiza** `grau_aderencia` e `justificativa`; caso contrário, **insere**.
7. Ao final, exibe um resumo: `oportunidades_analisadas`, `docentes_avaliados`, `compatibilidades_inseridas` e `compatibilidades_atualizadas`.

```sql
CALL sp_classificar_oportunidades();
```

> A classe (Alta/Média/Baixa) fica registrada **dentro do texto** da justificativa, pois a tabela `docente_desafio` armazena apenas o percentual.

---

### Procedure 2 — Relatório de potencial de parceria
Arquivo: [`dql/Procedure2.sql`](dql/Procedure2.sql)

Gera um relatório que indica quais empresas de um setor têm maior potencial de parceria com a universidade.

#### Tabela `relatorio_prospeccao`
Armazena o resultado de cada execução: empresa, setor, `qtd_oportunidades`, `qtd_docentes`, `qtd_projetos`, `pontuacao`, `classificacao` (`Alto`/`Medio`/`Baixo`) e `data_geracao`. A restrição `UNIQUE (cnpj, id_setor, data_geracao)` impede duplicidade da mesma empresa e setor na mesma data (desafio adicional do enunciado).

#### `fn_calcular_potencial_empresa(p_cnpj, p_id_setor)` → `INT`
Calcula a pontuação de uma empresa em um setor:

| Critério | Pontos |
|----------|--------|
| Cada oportunidade do setor em que a empresa demonstrou interesse | **40** |
| Cada docente distinto compatível com essas oportunidades | **10** |
| Cada projeto acadêmico distinto (coordenado ou orientado) desses docentes | **5** |

```
pontuação = (oportunidades × 40) + (docentes × 10) + (projetos × 5)
```

#### `sp_relatorio_potencial_parcerias(p_id_setor)`
1. Valida o setor; se não existir, dispara erro (`SIGNAL SQLSTATE '45000'` — *"Setor industrial não encontrado."*).
2. **Cursor externo** percorre as empresas vinculadas ao setor (`empresa_setor`).
3. Para cada empresa, um **cursor interno** percorre as oportunidades do setor em que ela demonstrou interesse. A cada oportunidade, acumula em **tabelas temporárias** (`tmp_docentes`, `tmp_projetos`) os docentes compatíveis e os projetos do portfólio deles. A chave primária das temporárias garante a contagem de itens **distintos**.
4. Obtém a pontuação com `fn_calcular_potencial_empresa` e classifica:

| Pontuação | Potencial |
|-----------|-----------|
| ≥ 100 | Alto |
| ≥ 50 e < 100 | Médio |
| < 50 | Baixo |

5. Grava em `relatorio_prospeccao` com `INSERT … ON DUPLICATE KEY UPDATE` (reexecutar no mesmo dia atualiza o registro em vez de duplicá-lo).
6. Ao final, retorna o relatório ordenado por pontuação (decrescente) e nome: empresa, oportunidades de interesse, docentes compatíveis, projetos relacionados, pontuação e potencial de parceria.

```sql
CALL sp_relatorio_potencial_parcerias(1);   -- 1 = id do setor industrial
```

> **Dica:** execute `sp_classificar_oportunidades()` **antes** do relatório. A Procedure 2 depende dos registros de `docente_desafio`, que a Procedure 1 alimenta.

---

## 9. Observações

- **Situação "Aberto":** o enunciado do PDF menciona oportunidades com situação `'Aberta'`, mas o schema define o `ENUM` como `'Aberto'`, e a procedure segue o schema.
- **Ordem de execução:** Q1 e Q3 dependem da view `vw_portfolio_docente`; as procedures dependem do schema e do povoamento.
- **Nome do arquivo da view:** o arquivo se chama `vw_portifolio_docente.sql`, mas a view criada se chama `vw_portfolio_docente` (grafia diferente). Use sempre `vw_portfolio_docente` nas consultas.
- **Campo `periodo`:** é texto livre (`MM/AAAA a MM/AAAA`). A consulta Q8 depende desse formato para converter a data final do projeto.
- **Dados fictícios:** todo o povoamento é fictício e serve apenas para validar as consultas.

---

## 10. Equipe

Os integrantes constam no minimundo (`docs/`):

- Anna Braga
- João Pedro Santiago
- Matheus Suzart
- Gustavo Celestino

---

## Licença

Consulte o arquivo [LICENSE](LICENSE).
