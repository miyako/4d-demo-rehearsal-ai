//%attributes = {}
var $dir : 4D.Folder:=Folder(fk database folder).folder("docs/documents")
var $report : Object:=cs.AcademyTests.new().runAll($dir)
ALERT(String($report.passed)+" / "+String($report.total)+" acceptance tests passed")
