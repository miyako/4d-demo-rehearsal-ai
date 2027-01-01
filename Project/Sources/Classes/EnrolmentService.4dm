Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function addEnsembleMember($ensembleID : Integer; $studentID : Integer; $actor : Text) : Object
	var $ensemble : cs.EnsemblesEntity:=ds.Ensembles.get($ensembleID)
	var $student : cs.StudentsEntity:=ds.Students.get($studentID)
	If (($ensemble=Null) | ($student=Null))
		return This.util.fail("Ensemble and student are required")
	End if
	var $existing : cs.EnsembleMembersEntity:=ds.EnsembleMembers.query("ensembleID = :1 AND studentID = :2 AND status = :3"; $ensembleID; $studentID; "Active").first()
	If ($existing#Null)
		var $again : Object:=This.util.ok()
		$again.member:=$existing
		$again.idempotent:=True
		return $again
	End if
	var $active : cs.EnsembleMembersSelection:=ds.EnsembleMembers.query("ensembleID = :1 AND status = :2"; $ensembleID; "Active")
	If ($active.length>=Num($ensemble.capacity))
		return This.util.fail("Ensemble is at capacity")
	End if
	START TRANSACTION
	$active:=ds.EnsembleMembers.query("ensembleID = :1 AND status = :2"; $ensembleID; "Active")
	If ($active.length>=Num($ensemble.capacity))
		CANCEL TRANSACTION
		return This.util.fail("Ensemble is at capacity")
	End if
	var $row : cs.EnsembleMembersEntity:=ds.EnsembleMembers.new()
	$row.ensembleID:=$ensembleID
	$row.studentID:=$studentID
	$row.joinedOn:=Current date
	$row.status:="Active"
	var $st : Object:=$row.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to add ensemble member")
	End if
	This.util.audit("Ensemble"; String($ensemble.ensembleCode); "AddMember"; $actor; ""; String($student.studentCode))
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.member:=$row
	return $res
