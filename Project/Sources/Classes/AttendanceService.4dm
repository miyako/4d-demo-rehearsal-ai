Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function record($p : Object) : Object
	var $session : cs.SessionsEntity:=ds.Sessions.get(This.util.safeInt($p.sessionID))
	var $student : cs.StudentsEntity:=ds.Students.get(This.util.safeInt($p.studentID))
	If (($session=Null) | ($student=Null))
		return This.util.fail("Session and student are required")
	End if
	var $mark : Text:=This.util.safeText($p.markCode)
	If (Length($mark)=0)
		return This.util.fail("markCode is required")
	End if
	var $policy : cs.PoliciesEntity:=ds.Policies.query("isActive = :1"; True).first()
	var $eligible : Boolean:=False
	If ($mark="CancelledStudent")
		var $notice : Integer:=This.util.safeInt($p.noticeHours)
		If (($policy#Null) & Bool($policy.studentLateCancelMakesCredit) & ($notice>=Num($policy.noticeHours)))
			$eligible:=True
		End if
	End if
	If ($mark="NoShow")
		$eligible:=(($policy#Null) & Bool($policy.noShowMakesCredit))
	End if
	If ($mark="CancelledTeacher")
		$eligible:=(($policy#Null) & Bool($policy.teacherCancelMakesCredit))
	End if
	START TRANSACTION
	var $row : cs.AttendanceRecordsEntity:=ds.AttendanceRecords.new()
	$row.sessionID:=Num($session.ID)
	$row.studentID:=Num($student.ID)
	$row.markCode:=$mark
	$row.minutesLate:=This.util.safeInt($p.minutesLate)
	$row.cancellationReason:=This.util.safeText($p.cancellationReason)
	$row.makeupEligible:=$eligible
	$row.noteText:=This.util.safeText($p.noteText)
	$row.recordedBy:=(Length(This.util.safeText($p.actor))>0) ? This.util.safeText($p.actor) : "Teacher"
	$row.recordedAtISO:=This.util.nowISO()
	$row.correctsID:=0
	$row.isCorrection:=False
	var $st : Object:=$row.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save attendance")
	End if
	var $credit : Object:=Null
	If ($eligible)
		$credit:=cs.MakeupService.new().issueForAttendance($row; $policy; String($row.recordedBy))
		If (Not(Bool($credit.success)))
			CANCEL TRANSACTION
			return $credit
		End if
	End if
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.attendance:=$row
	$res.credit:=$credit
	return $res
	
Function correct($attendanceID : Integer; $newMark : Text; $actor : Text; $note : Text) : Object
	var $prior : cs.AttendanceRecordsEntity:=ds.AttendanceRecords.get($attendanceID)
	If ($prior=Null)
		return This.util.fail("Attendance row not found")
	End if
	START TRANSACTION
	var $row : cs.AttendanceRecordsEntity:=ds.AttendanceRecords.new()
	$row.sessionID:=Num($prior.sessionID)
	$row.studentID:=Num($prior.studentID)
	$row.markCode:=$newMark
	$row.minutesLate:=Num($prior.minutesLate)
	$row.cancellationReason:=String($prior.cancellationReason)
	$row.makeupEligible:=Bool($prior.makeupEligible)
	$row.noteText:=$note
	$row.recordedBy:=$actor
	$row.recordedAtISO:=This.util.nowISO()
	$row.correctsID:=Num($prior.ID)
	$row.isCorrection:=True
	var $st : Object:=$row.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save attendance correction")
	End if
	This.util.audit("Attendance"; String($prior.ID); "Correct"; $actor; String($prior.markCode); $newMark)
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.attendance:=$row
	$res.priorStillPresent:=(ds.AttendanceRecords.get($attendanceID)#Null)
	return $res
