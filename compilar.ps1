$ErrorActionPreference = 'Stop'
$python = (Get-Command python -ErrorAction Stop).Source
$inkscape = Join-Path $env:LOCALAPPDATA 'Programs\Inkscape-Tesis\bin'
if (Test-Path "$inkscape\inkscape.com") {
    $env:Path = "$inkscape;$env:Path"
}
Get-Command inkscape.com -ErrorAction Stop | Out-Null

# Matplotlib supplies the exact fonts used by the SVG labels.
$fonts = & $python -c "import matplotlib; print(matplotlib.get_data_path() + '/fonts/ttf')"
if ($LASTEXITCODE -ne 0) { throw 'Se requiere Matplotlib para las fuentes de las figuras.' }
$fonts = [System.Security.SecurityElement]::Escape($fonts.Replace('\', '/'))
$env:FONTCONFIG_FILE = [System.IO.Path]::GetTempFileName()
try {
    Set-Content -Encoding UTF8 -Path $env:FONTCONFIG_FILE -Value "<fontconfig><dir>$fonts</dir><dir>C:/Windows/Fonts</dir><cachedir prefix='xdg'>fontconfig</cachedir></fontconfig>"
    Push-Location $PSScriptRoot
    try {
        latexmk -g -pdf -pdflatex="pdflatex --enable-write18 -interaction=nonstopmode -file-line-error %O %S" main.tex
        if ($LASTEXITCODE -ne 0) { throw 'Error de compilacion. Consulte main.log.' }
    } finally {
        Pop-Location
    }
} finally {
    Remove-Item -LiteralPath $env:FONTCONFIG_FILE
}
