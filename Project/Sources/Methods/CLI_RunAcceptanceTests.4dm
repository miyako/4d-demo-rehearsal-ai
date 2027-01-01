//%attributes = {}
var $root : 4D.Folder:=Folder(fk database folder)
var $pdfDir : 4D.Folder:=$root.folder("docs/documents")
var $evDir : 4D.Folder:=$root.folder("docs/evidence")
If (Not($pdfDir.exists))
	$pdfDir.create()
End if
If (Not($evDir.exists))
	$evDir.create()
End if
var $report : Object:=cs.AcademyTests.new().runAll($pdfDir)
$evDir.file("acceptance-results.json").setText(JSON Stringify($report; *); "UTF-8")
var $ext : Object:=cs.ExternalService.new().fetchLive("Nager.Date"; "https://date.nager.at/api/v3/PublicHolidays/2027/GB"; "GB-2027")
$evDir.file("external-evidence.json").setText(JSON Stringify($ext; *); "UTF-8")
FLUSH CACHE
