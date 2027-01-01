//%attributes = {}
var $root : 4D.Folder:=Folder(fk database folder)
var $evDir : 4D.Folder:=$root.folder("docs/evidence")
If (Not($evDir.exists))
	$evDir.create()
End if
var $opts : Object:=New object("targets"; New collection("arm64_macOS_lib"; "x86_64_generic"))
var $res : Object:=Compile project($opts)
$evDir.file("compile-results.json").setText(JSON Stringify($res; *); "UTF-8")
