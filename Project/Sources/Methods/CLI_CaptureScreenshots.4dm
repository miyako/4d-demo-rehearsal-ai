//%attributes = {}
// Runtime captures. Requires a non-headless 4D process.
var $mode : Text:=""
var $unused : Integer:=Get database parameter(User param value; $mode)
cs.DemoDataSeeder.new().ensureSeeded()
var $root : 4D.Folder:=Folder(fk database folder).folder("docs/evidence/screenshots")
If (Not($root.exists))
	$root.create()
End if
var $data : Object:=New object("initialPage"; 1)
var $win : Integer:=Open form window("MainWorkbench"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("MainWorkbench"; $data; *)
var $pages : Collection:=New collection(1; 2; 3)
var $names : Collection:=New collection("today"; "term"; "leave")
var $i : Integer
For ($i; 0; 2)
	FORM GOTO PAGE($pages[$i])
	Rehearsal_RefreshWorkbench(Form)
	var $shot : Picture
	FORM SCREENSHOT($shot)
	WRITE PICTURE FILE($root.file("runtime-"+$names[$i]+".png").platformPath; $shot)
End for
ACCEPT
CLOSE WINDOW($win)
QUIT 4D
