# Projeto de Infraestrutura Multicloud com Terraform (AWS + Azure)

**Organização:** TechFusion Corp  
**Ambiente:** Produção/Laboratório

---

## 1. Contexto do Projeto

A **TechFusion Corp** é uma empresa fictícia que trabalha com streaming de dados em tempo real e está adotando uma estratégia **multicloud** para garantir alta disponibilidade, resiliência e conformidade com legislações regionais.

A proposta deste trabalho é:

- Utilizar a **AWS** como nuvem principal para computação e armazenamento de dados
- Utilizar a **Azure** como nuvem secundária para aplicações web e processamento
- Descrever e versionar toda a infraestrutura com **Terraform**
- Implementar pipeline CI/CD no **Azure DevOps**

A infraestrutura foi projetada para ambiente de produção, utilizando serviços Free Tier quando possível, mantendo uma estrutura corporativa realista.

## 2. Arquitetura da Solução

### 2.1. Diagrama da Arquitetura

### 2.2. Visão Geral

A solução foi dividida em três blocos principais, cada um com uma responsabilidade definida:

| Bloco | Nuvem | Responsabilidade | Região |
| :--- | :--- | :--- | :--- |
| **AWS** | Camada de Dados & Computação | VPC, EC2, S3 (dados brutos), DynamoDB (metadados) | `us-east-1` |
| **Azure** | Camada de Aplicação | Resource Group, VNet, App Service, Storage Account | `Central US` |
| **Orquestração** | CI/CD | Pipeline Azure DevOps executando Terraform | N/A |

## 3. Recursos Criados na AWS

### 3.1. Rede e Computação

| Recurso | Descrição | Configuração |
| :--- | :--- | :--- |
| **VPC principal** | `aws_vpc.main` | CIDR: `10.0.0.0/16`. DNS e hostnames habilitados. |
| **Subnet pública** | `aws_subnet.public` | CIDR: `10.0.1.0/24`. `map_public_ip_on_launch = true`. |
| **Instância EC2** | `aws_instance.web` | Tipo: `t3.micro`. AMI: Amazon Linux 2. |
| **Security Group** | `aws_security_group.ssh` | Acesso SSH (porta 22) liberado. |

_Uso de tags padrão:_ `Project`, `Environment`, `CostCenter`.

### 3.2. Armazenamento de Dados

- **Bucket S3 de dados brutos:** `aws_s3_bucket.raw_data`
  - **Nome:** `techfusion-raw-data-2a71eeb1`
  - **Função:** Camada de armazenamento de dados brutos (RAW).
  - **Segurança:** Bloqueio de acesso público habilitado.

### 3.3. Banco de Dados NoSQL

- **Tabela DynamoDB:** `aws_dynamodb_table.metadata`
  - **Nome:** `TechFusionMetadata`
  - **Modo de Cobrança:** `PAY_PER_REQUEST` (on-demand).
  - **Chave de Partição:** `id` (tipo string).
  - **Função:** Armazenar metadados das aplicações.

## 4. Recursos Criados na Azure

### 4.1. Resource Group e Gerenciamento

- **Resource Group do projeto:** `azurerm_resource_group.main`
  - **Nome:** `rg-techfusion-lab`
  - **Localização:** `Central US`

### 4.2. Rede Virtual

| Recurso | Descrição | Configuração |
| :--- | :--- | :--- |
| **Virtual Network** | `azurerm_virtual_network.main` | Address space: `10.1.0.0/16`. |
| **Subnet de aplicação** | `azurerm_subnet.public` | Prefixo: `10.1.1.0/24`. |

### 4.3. Armazenamento e Aplicação

| Recurso | Descrição | Configuração |
| :--- | :--- | :--- |
| **Storage Account** | `azurerm_storage_account.main` | Tipo: `Standard / LRS`. |
| **App Service Plan** | `azurerm_service_plan.main` | Tipo: `Linux`. SKU: `F1` (Free). |
| **Linux Web App** | `azurerm_linux_web_app.main` | Stack: `.NET 7.0`. |

**Principais Application Settings (Variáveis de Ambiente):**

Essas variáveis são configuradas automaticamente pelo Terraform e permitem que a aplicação Azure interaja com os serviços AWS:

- `S3_BUCKET`: `techfusion-raw-data-2a71eeb1`
- `DYNAMODB_TABLE`: `TechFusionMetadata`
- `AWS_REGION`: `us-east-1`
- `STORAGE_ACCOUNT`: Nome da Storage Account Azure

## 5. Integração Multicloud

A integração entre AWS e Azure foi implementada através de **passagem de parâmetros** entre módulos Terraform e configuração automática das variáveis de ambiente.

### 5.1. Passagem de Parâmetros entre Módulos

- **Módulo AWS (outputs):** Expõe o nome do bucket S3 (`raw_data_bucket_name`) e o nome da tabela DynamoDB (`dynamodb_table_name`)
- **Módulo Azure (variáveis):** Recebe esses valores (`s3_bucket_name`, `dynamodb_table_name`) para configurar o App Service
- **Configuração Automática:** Variáveis são injetadas via `app_settings` no Web App

### 5.2. Fluxo de Dados

O Web App hospedado na Azure utiliza as `app_settings` para:

1. **Leitura:** Acessar dados do **S3** e **DynamoDB** na AWS
2. **Processamento:** Executar a lógica de aplicação
3. **Persistência:** Armazenar resultados na **Storage Account** Azure

## 6. Decisões de Design

| Decisão | Descrição | Vantagem |
| :--- | :--- | :--- |
| **Arquitetura Multicloud** | AWS para dados + Azure para aplicação | Resiliência e aproveitamento de melhores serviços |
| **Terraform Modular** | Módulos separados para AWS e Azure | Reutilização e organização do código |
| **Serviços Gerenciados** | EC2, S3, DynamoDB, App Service | Redução de overhead operacional |
| **Free Tier** | t3.micro, F1 App Service | Otimização de custos para laboratório |
| **Configuração Dinâmica** | Variáveis de ambiente via Terraform | Flexibilidade entre ambientes |

## 7. Deploy com Terraform

### 7.1. Pré-requisitos
- Terraform 1.0+
- AWS CLI configurado
- Azure CLI autenticado
- Credenciais com permissões adequadas

### 7.2. Comandos de Deploy

Na pasta `CLOUD/`, execute a sequência:

```bash
# Inicialização
terraform init

# Formatação e validação
terraform fmt
terraform validate

# Planejamento e aplicação
terraform plan
terraform apply

### 7.3. Outputs Esperados

Apply complete! Resources: 17 added, 0 changed, 0 destroyed.

Outputs:
aws_ec2_ip = "3.235.58.122"
azure_app_url = "app-techfusion-fdb7.azurewebsites.net"
dynamodb_table = "TechFusionMetadata"
resource_group_name_azure = "rg-techfusion-lab"
s3_bucket = "techfusion-raw-data-2a71eeb1"

##$ 8. Pipeline CI/CD no Azure DevOps

### 8.1. Estrutura da Pipeline
Trigger: Disparada em push para o branch main

Agente: ubuntu-latest (Microsoft-hosted)

Etapas Principais:

Instalação do Terraform

terraform init e terraform validate

terraform plan para revisão

terraform apply para implantação

### 8.2. Objetivos da Pipeline
Validação automática do código Terraform

Deploy consistente e reproduzível

Rastreabilidade de mudanças

Integração contínua entre AWS e Azure

### 9. Boas Práticas Adotadas

### 9.1. Segurança
Security Groups com regras restritivas

Bloqueio de acesso público no S3

TLS 1.2 obrigatório no Azure

Credenciais via variáveis de ambiente

### 9.2. Gerenciamento
Tags padronizadas em todos os recursos

Estrutura modular do Terraform

Versionamento com Git

Documentação completa

### 9.3. Custos
Utilização de recursos Free Tier

Monitoramento de custos via tags

Seleção de regiões econômicas

### 10. Conclusão

O projeto implementa com sucesso uma arquitetura multicloud integrada, onde:

A AWS fornece a base de computação (EC2) e armazenamento (S3, DynamoDB)

A Azure hospeda a aplicação web (App Service) e armazenamento complementar

O Terraform gerencia toda a infraestrutura como código

O Azure DevOps automatiza o processo de CI/CD

Esta implementação demonstra a viabilidade técnica de estratégias multicloud, oferecendo resiliência, flexibilidade e aproveitamento dos melhores serviços de cada provedor em um cenário corporativo realista.
