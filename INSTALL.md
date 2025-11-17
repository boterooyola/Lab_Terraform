# Instalación de Herramientas

## Terraform

### Linux
```bash
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

### macOS
```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

### Windows
```powershell
choco install terraform
```

Verificar: `terraform version`

## Azure CLI

### Linux
```bash
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

### macOS
```bash
brew update && brew install azure-cli
```

### Windows
Descargar desde: https://aka.ms/installazurecliwindows

Verificar: `az version`

## Node.js (opcional, para pruebas locales)

### Linux/macOS
```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
source ~/.bashrc
nvm install 18
nvm use 18
```

### Windows
Descargar desde: https://nodejs.org/

Verificar: `node --version`

## Configuración Azure

```bash
az login
az account list --output table
az account set --subscription <SUBSCRIPTION_ID>
az account show
```
