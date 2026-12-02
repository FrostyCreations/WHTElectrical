<#
  WHT Electrical email signature installer for CLASSIC Outlook (Windows).

  Why this exists: pasting the signature into classic Outlook saves a COPY
  of the banner inside the signature, and Outlook attaches pictures to every
  email by default. A copy never changes, so the seasonal banner switch on
  whtelectrical.co.za can't reach it. This script:
    1. writes the signature file so the banner is a LINK to the website;
    2. sets Outlook's "Send Pictures With Document" to 0, so linked pictures
       go out as links instead of being attached.

  Run it on the person's PC, with Outlook closed, in PowerShell:
    powershell -ExecutionPolicy Bypass -File .\install-wht-signature.ps1 `
      -Lines "Thank you for the opportunity to be of service,","","Kind Regards,","","Wayne Taylor" `
      -Phone "083 306 1267"

  Then open Outlook: File > Options > Mail > Signatures, pick "WHT Standard"
  for New messages (and for Replies/forwards if wanted), and delete the old
  pasted signature. Send a test: the banner must NOT arrive as image001.gif.

  -Lines  : the personal lines above the banner ("" = blank line)
  -Phone  : optional direct number, shown as a blue tap-to-call link
  -SignatureName : name shown in Outlook (default "WHT Standard")
  -OutDir / -SkipRegistry : for testing only
  Source: build/email-signature/install-wht-signature.ps1 (WHT Website repo)
#>
param(
    [string[]]$Lines = @('Kind regards,', '', 'Your Name'),
    [string]$Phone = '',
    [string]$SignatureName = 'WHT Standard',
    [string]$OutDir = (Join-Path $env:APPDATA 'Microsoft\Signatures'),
    [switch]$SkipRegistry
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Web
function Get-Html([string]$s) { [System.Web.HttpUtility]::HtmlEncode($s) }

if (-not $SkipRegistry -and (Get-Process -Name OUTLOOK -ErrorAction SilentlyContinue)) {
    Write-Host 'Please close Outlook first, then run this again.' -ForegroundColor Yellow
    exit 1
}

# ---------- personal lines (Aptos 12, not bold) ----------
$font = "font-family:Aptos,Calibri,'Segoe UI',Arial,sans-serif;font-size:12pt;color:#2B2B2B;"
$personal = foreach ($l in $Lines) {
    if ($l -eq '') { "<p style=""margin:0;$font"">&nbsp;</p>" }
    else { "<p style=""margin:0;$font"">$(Get-Html $l)</p>" }
}
if ($Phone) {
    $tel = '+27' + (($Phone -replace '\D', '') -replace '^0', '')
    $personal += "<p style=""margin:0;$font""><a href=""tel:$tel"" style=""color:#2D52A3;text-decoration:none;"">$(Get-Html $Phone)</a></p>"
}
$personal = $personal -join "`r`n"

# ---------- the signature: banner is a web link, never a local file ----------
$banner = 'https://whtelectrical.co.za/assets/img/wht-email-signature.gif'
$sf = "font-family:Aptos,Calibri,'Segoe UI',Arial,sans-serif;"
$html = @"
<html><head><meta http-equiv="Content-Type" content="text/html; charset=utf-8"></head>
<body>
$personal
<p style="margin:0;">&nbsp;</p>
<table cellpadding="0" cellspacing="0" border="0" width="600" style="width:600px;border-collapse:collapse;$sf">
  <tr><td style="padding:0;">
    <a href="https://whtelectrical.co.za/"><img src="$banner" width="600" height="160" alt="WHT Electrical &ndash; Problems Found. Solutions Delivered." style="display:block;width:600px;height:160px;border:0;"></a>
  </td></tr>
  <tr><td style="padding:10px 0 0 0;${sf}font-size:10pt;line-height:15pt;color:#2B2B2B;">
    <a href="tel:+27833061267" style="color:#2D52A3;text-decoration:none;font-weight:bold;">083&nbsp;306&nbsp;1267</a>
    &nbsp;&middot;&nbsp;
    <a href="tel:+27839522925" style="color:#2D52A3;text-decoration:none;font-weight:bold;">083&nbsp;952&nbsp;2925</a>
    &nbsp;&middot;&nbsp;
    <a href="https://wa.me/27833061267" style="color:#2D52A3;text-decoration:none;">WhatsApp</a>
    &nbsp;&middot;&nbsp;
    <a href="mailto:info@whtelectrical.co.za" style="color:#2D52A3;text-decoration:none;">info@whtelectrical.co.za</a>
    &nbsp;&middot;&nbsp;
    <a href="https://whtelectrical.co.za/" style="color:#2D52A3;text-decoration:none;">whtelectrical.co.za</a>
  </td></tr>
  <tr><td style="padding:2px 0 0 0;${sf}font-size:9pt;line-height:13.5pt;color:#55606E;">32 Webb Street, Northmead, Benoni, Gauteng</td></tr>
  <tr><td style="padding:12px 0 0 0;${sf}font-size:8pt;line-height:11pt;color:#6B7280;">
    This email and any attachments are confidential and meant only for the person or business it is addressed to. If you received it by mistake, please let the sender know and delete it; do not copy, share or use its contents. WHT Electrical handles personal information in line with the Protection of Personal Information Act (POPIA) and its Privacy Policy at <a href="https://whtelectrical.co.za/privacy-policy/" style="color:#6B7280;text-decoration:underline;">whtelectrical.co.za/privacy-policy</a>. Email can be intercepted or changed after it is sent, and WHT Electrical is not liable for any loss caused by a virus or by such changes.
  </td></tr>
</table>
</body></html>
"@

$text = (($Lines + $(if ($Phone) { $Phone })) -join "`r`n") + "`r`n`r`nWHT Electrical | 083 306 1267 | 083 952 2925 | info@whtelectrical.co.za | whtelectrical.co.za`r`n32 Webb Street, Northmead, Benoni, Gauteng"

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$htm = Join-Path $OutDir "$SignatureName.htm"
$txt = Join-Path $OutDir "$SignatureName.txt"
# A leftover _files folder from a pasted signature of the same name holds the old banner copy.
$filesDir = Join-Path $OutDir "${SignatureName}_files"
if (Test-Path $filesDir) { Remove-Item -Recurse -Force $filesDir }
[System.IO.File]::WriteAllText($htm, $html, (New-Object System.Text.UTF8Encoding($true)))
[System.IO.File]::WriteAllText($txt, $text, (New-Object System.Text.UTF8Encoding($true)))
Write-Host "Signature written: $htm" -ForegroundColor Green

# ---------- send linked pictures as links ----------
if (-not $SkipRegistry) {
    $versions = @(Get-ChildItem 'HKCU:\Software\Microsoft\Office' -ErrorAction SilentlyContinue |
        Where-Object { $_.PSChildName -match '^\d+\.0$' -and (Test-Path (Join-Path $_.PSPath 'Outlook')) } |
        ForEach-Object { $_.PSChildName })
    if (-not $versions) { $versions = @('16.0') }
    foreach ($v in $versions) {
        $key = "HKCU:\Software\Microsoft\Office\$v\Outlook\Options\Mail"
        New-Item -Path $key -Force | Out-Null
        New-ItemProperty -Path $key -Name 'Send Pictures With Document' -PropertyType DWord -Value 0 -Force | Out-Null
        Write-Host "Outlook $v : linked pictures will be sent as links." -ForegroundColor Green
    }
}

Write-Host ''
Write-Host 'Next: open Outlook > File > Options > Mail > Signatures, choose' -NoNewline
Write-Host " '$SignatureName' " -ForegroundColor Cyan -NoNewline
Write-Host 'for New messages, delete the old pasted signature, and send a test email.'
