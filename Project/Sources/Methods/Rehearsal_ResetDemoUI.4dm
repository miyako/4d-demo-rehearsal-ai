//%attributes = {}
var $answer : Text:=Request("Type RESET to rebuild the demonstration"; "")
If ((OK=1) & ($answer="RESET"))
	cs.DemoDataSeeder.new().resetDemo()
	ALERT("Demonstration data rebuilt")
End if
