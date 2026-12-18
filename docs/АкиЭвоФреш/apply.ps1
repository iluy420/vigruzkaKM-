param([Parameter(Mandatory)][string]$Root)
$ErrorActionPreference = 'Stop'
$ext = Join-Path $Root 'DataProcessors/AkiTorgEvotor/Forms/Форма/Ext'
$module = Join-Path $ext 'Form/Module.bsl'
$form = Join-Path $ext 'Form.xml'
if ((Get-FileHash $module).Hash -ne 'DDE2B0C66644C21259C7077A16A2D1748CAC864B54854A2EE08871311C42B6AC' -or
    (Get-FileHash $form).Hash -ne '663D5496DBB0A1942E1BC0AC55E616D1F705AF7A7B33625FB48D82F33BAFDD14') {
    throw 'Требуется исходная выгрузка 1.2.211 из Конфигуратора 8.3.27.2342'
}
$f = Get-Content $module -Encoding UTF8
$x = Get-Content $form -Encoding UTF8
$parts = (Get-Content "$PSScriptRoot/changes.bsl" -Raw -Encoding UTF8).TrimEnd() -split '\r?\n// ---\r?\n'
if ($parts.Count -ne 7) { throw 'Неполный комплект изменений' }
$f[4439] = $parts[0]
$f[4574] = $parts[1]
$f[5079] = $parts[3]
$f[5152] = $parts[4]
$f[5327] = $parts[5]
$f[5329] = $parts[6]
foreach ($j in 6531,6538) {
    $x[$j] = $x[$j].Replace('<Visible>false</Visible>', '<ReadOnly>true</ReadOnly>')
}
$x[10317] = $x[10317].Replace('>Тип<', '>Тип / маркировка<')
Set-Content $module ($f[0..4574] + $f[4590..5041] + @($parts[2]) + $f[5042..($f.Count-1)]) -Encoding UTF8
Set-Content $form $x -Encoding UTF8
