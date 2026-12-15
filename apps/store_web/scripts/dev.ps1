# تشغيل لوحة store_web — يستخدم Node من .tools إن وُجد، وإلا من PATH.
$ErrorActionPreference = "Stop"
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$portableNode = Join-Path $repoRoot ".tools\node\node.exe"
$npmCli = Join-Path $repoRoot ".tools\node\node_modules\npm\bin\npm-cli.js"
$appDir = Join-Path $repoRoot "apps\store_web"
Set-Location $appDir

if (-not (Test-Path ".env")) {
  Copy-Item ".env.example" ".env"
  Write-Host "Created .env from .env.example"
}

if (-not (Test-Path "node_modules")) {
  if (Test-Path $portableNode) {
    & $portableNode $npmCli install
  } else {
    npm install
  }
}

if (Test-Path $portableNode) {
  & $portableNode (Join-Path $repoRoot ".tools\node\node_modules\npm\bin\npx-cli.js") vite
} else {
  npm run dev
}