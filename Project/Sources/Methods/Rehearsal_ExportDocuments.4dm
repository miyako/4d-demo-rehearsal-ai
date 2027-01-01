//%attributes = {}
var $dir : 4D.Folder:=Folder(fk database folder).folder("docs/documents")
If (Not($dir.exists))
	$dir.create()
End if
var $docs : cs.DocumentService:=cs.DocumentService.new()
var $a : Object:=$docs.generateProgressReport("S-AMI"; $dir; "Programme director")
var $b : Object:=$docs.generateTuitionStatement("INV-AMI-SPR"; $dir; "Finance coordinator")
var $c : Object:=$docs.generateSubstitutionPack("T-HELENA"; $dir; "School administrator")
ALERT("Progress: "+String($a.success)+"\rTuition: "+String($b.success)+"\rSubstitution: "+String($c.success))
