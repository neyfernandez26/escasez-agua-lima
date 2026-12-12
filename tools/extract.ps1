$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Force -Path tmp,data,assets/images,documents,datasets | Out-Null
Add-Type -AssemblyName System.IO.Compression.FileSystem
$taskSource=Join-Path $PWD 'Escasez_Agua_Potable_Lima_Final_v3.docx'
if(!(Test-Path -LiteralPath $taskSource)){$taskSource=Join-Path $PWD 'documents/informe-final.docx'}
$zip=[IO.Compression.ZipFile]::OpenRead($taskSource)
$r=[IO.StreamReader]::new($zip.GetEntry('word/document.xml').Open()); [xml]$xml=$r.ReadToEnd(); $r.Close()
$ns=[Xml.XmlNamespaceManager]::new($xml.NameTable); $ns.AddNamespace('w','http://schemas.openxmlformats.org/wordprocessingml/2006/main')
$paras=$xml.SelectNodes('//w:body/w:p | //w:body/w:tbl/w:tr',$ns) | ForEach-Object { ($_.SelectNodes('.//w:t',$ns) | ForEach-Object {$_.InnerText}) -join ' ' }; [IO.File]::WriteAllLines((Join-Path $PWD 'tmp/informe.txt'),$paras)
$tables=@(); foreach($t in $xml.SelectNodes('//w:body/w:tbl',$ns)){ $rows=@(); foreach($row in $t.SelectNodes('w:tr',$ns)){ $cells=@(); foreach($c in $row.SelectNodes('w:tc',$ns)){$cells+= (($c.SelectNodes('.//w:t',$ns)|ForEach-Object {$_.InnerText}) -join '')}; $rows+= ,$cells }; $tables+= ,$rows }
ConvertTo-Json -Depth 10 -InputObject $tables | Set-Content -Encoding UTF8 tmp/tables.json
$blocks=@(); foreach($p in $xml.SelectNodes('//w:body/w:p',$ns)){ $txt=($p.SelectNodes('.//w:t',$ns)|ForEach-Object {$_.InnerText}) -join ''; $imgs=@($p.SelectNodes('.//*[local-name()="blip"]') | ForEach-Object {$_.GetAttribute('embed','http://schemas.openxmlformats.org/officeDocument/2006/relationships')}); $blocks+=@{text=$txt;images=$imgs} }
ConvertTo-Json -Depth 6 -InputObject $blocks | Set-Content -Encoding UTF8 tmp/blocks.json
$r=[IO.StreamReader]::new($zip.GetEntry('word/_rels/document.xml.rels').Open()); $r.ReadToEnd() | Set-Content -Encoding UTF8 tmp/rels.xml; $r.Close()
$r=[IO.StreamReader]::new($zip.GetEntry('docProps/core.xml').Open()); $r.ReadToEnd() | Set-Content -Encoding UTF8 tmp/core.xml; $r.Close(); foreach($taskEntry in $zip.Entries){if($taskEntry.FullName -like 'word/media/*'){[IO.Compression.ZipFileExtensions]::ExtractToFile($taskEntry,(Join-Path $PWD ('assets/images/'+$taskEntry.Name)),$true)}}; $zip.Dispose()
if(Test-Path -LiteralPath 'Escasez_Agua_Potable_Lima_Final_v3.docx'){Copy-Item -LiteralPath Escasez_Agua_Potable_Lima_Final_v3.docx -Destination documents/informe-final.docx}
if(Test-Path -LiteralPath 'Escasez_Agua_Lima.mdl'){Copy-Item -LiteralPath Escasez_Agua_Lima.mdl -Destination documents/Escasez_Agua_Lima.mdl}
if(Test-Path -LiteralPath 'diagramaForrester.pdf'){Copy-Item -LiteralPath diagramaForrester.pdf -Destination documents/diagrama-forrester.pdf}
