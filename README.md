Projeto Terraform — AWS VPC + EC2 (com acesso via Session Manager)

Este repositório contém a definição de infraestrutura em **Terraform** para provisionar uma VPC simplificada na AWS, com subnets públicas e privadas, NAT Gateway, Internet Gateway e uma instância EC2 em subnet privada.  
A ideia é manter boas práticas de segurança: nada de chaves `.pem` e sem IP público direto na EC2. O acesso é feito via **AWS Systems Manager Session Manager**, usando IAM Role.

---

## 🔹 Estrutura do projeto

- **`providers.tf`** → define o provider AWS.  
- **`backend.tf`** → backend remoto em S3 para state do Terraform.  
- **`variables.tf`** → variáveis globais (nome do projeto, região, tags, tipo de instância, etc).  
- **`vpc.tf`** → criação da VPC principal (`10.0.0.0/16`).  
- **`igw.tf`** → Internet Gateway para saída das subnets públicas.  
- **`public_subnets.tf`** → subnet pública (`10.0.32.0/24`), com rota para o IGW.  
- **`nat_gateway.tf`** → Elastic IP + NAT Gateway dentro da subnet pública.  
- **`private_subnets.tf`** → subnet privada (`10.0.0.0/20`), rota de saída via NAT.  
- **`ec2.tf`** →  
  - Security Group sem ingress (somente egress liberado).  
  - IAM Role + Instance Profile com `AmazonSSMManagedInstanceCore`.  
  - EC2 ARM64 (Amazon Linux 2 com Docker), sem IP público, com disco GP3 criptografado.  

---

## 🔹 Boas práticas aplicadas

- **Segurança:**  
  - EC2 em subnet privada, sem IP público.  
  - Conexão apenas via Session Manager.  
  - Security Group só com egress.  
  - IMDSv2 obrigatório para metadados.  
  - Disco raiz criptografado.  

- **Rede:**  
  - Subnet pública → Internet Gateway.  
  - Subnet privada → NAT Gateway (para updates e saída).  

- **Governança:**  
  - Tags consistentes (`Environment`, `Terraform`, `Name`).  
  - Backend remoto em S3 para o state.  

---

## 🔹 Como iniciar o projeto

```bash
terraform init -backend-config=bootstrap/backend.tfvars
terraform plan -var-file=bootstrap/terraform.tfvars
terraform apply -var-file=bootstrap/terraform.tfvars
