//%attributes = {}
var $mode : Text:=""
var $paramCode : Integer:=Get database parameter(User param value; $mode)
var $root : 4D.Folder:=Folder(fk database folder)
var $evDir : 4D.Folder:=$root.folder("docs/evidence")
If (Not($evDir.exists))
	$evDir.create()
End if
var $util : cs.AcademyUtil:=cs.AcademyUtil.new()
var $res : Object:=New object("mode"; $mode; "executedAtISO"; $util.nowISO(); "passed"; False; "detail"; "")
Case of
	: ($mode="write")
		cs.DemoDataSeeder.new().ensureSeeded()
		var $existing : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-PERSIST").first()
		If ($existing#Null)
			$existing.drop()
		End if
		var $row : cs.StudentsEntity:=ds.Students.new()
		$row.studentCode:="S-PERSIST"
		$row.givenName:="Persist"
		$row.familyName:="Check"
		$row.dateOfBirth:=!2015-01-01!
		$row.levelName:="Sentinel"
		$row.primaryInstrument:="Piano"
		$row.locationID:=Num(ds.Locations.query("locationCode = :1"; "LOC-RIV").first().ID)
		$row.emergencyName:="Check household"
		$row.emergencyPhone:="07700 900999"
		$row.consentPhoto:=False
		$row.consentMedical:=True
		$row.needsAccessible:=False
		$row.medicalNotes:="persistence sentinel"
		$row.isActive:=True
		$row.enrolledOn:=!2027-01-11!
		var $st : Object:=$row.save()
		$res.passed:=Bool($st.success)
		$res.detail:=Bool($st.success) ? "Wrote sentinel pupil S-PERSIST" : "Failed to write sentinel"
		FLUSH CACHE
		$evDir.file("persistence-write.json").setText(JSON Stringify($res; *); "UTF-8")
	: ($mode="verify")
		var $found : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-PERSIST").first()
		If (($found#Null) & (String($found.familyName)="Check") & (String($found.medicalNotes)="persistence sentinel"))
			$res.passed:=True
			$res.detail:="S-PERSIST survived a full tool4d restart and was removed."
			$found.drop()
			FLUSH CACHE
		Else
			$res.detail:="Sentinel pupil was missing after restart"
		End if
		$evDir.file("persistence-results.json").setText(JSON Stringify($res; *); "UTF-8")
	Else
		$res.detail:="Unknown mode: "+$mode
		$evDir.file("persistence-results.json").setText(JSON Stringify($res; *); "UTF-8")
End case
