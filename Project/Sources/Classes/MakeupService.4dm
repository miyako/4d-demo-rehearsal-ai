Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function issueForAttendance($row : cs.AttendanceRecordsEntity; $policy : cs.PoliciesEntity; $actor : Text) : Object
	If (Not(Bool($row.makeupEligible)))
		return This.util.fail("Attendance is not eligible for a make-up credit")
	End if
	var $prior : cs.MakeupCreditsEntity:=ds.MakeupCredits.query("sourceSessionID = :1 AND studentID = :2"; Num($row.sessionID); Num($row.studentID)).first()
	If ($prior#Null)
		var $again : Object:=This.util.ok()
		$again.credit:=$prior
		$again.idempotent:=True
		return $again
	End if
	var $credit : cs.MakeupCreditsEntity:=ds.MakeupCredits.new()
	$credit.creditCode:=This.util.nextCode("MUC"; ds.MakeupCredits.getCount())+"-S"+String(Num($row.studentID))
	$credit.studentID:=Num($row.studentID)
	$credit.sourceSessionID:=Num($row.sessionID)
	$credit.policyCode:=String($policy.policyCode)
	$credit.status:="Open"
	$credit.issuedAtISO:=This.util.nowISO()
	var $session : cs.SessionsEntity:=ds.Sessions.get(Num($row.sessionID))
	var $base : Date:=Current date
	If ($session#Null)
		$base:=$session.sessionDate
	End if
	$credit.expiresOn:=This.util.addDays($base; Num($policy.creditValidDays))
	$credit.idempotencyKey:="ATT-"+String(Num($row.ID))
	var $st : Object:=$credit.save()
	If (Not(Bool($st.success)))
		return This.util.fail("Failed to issue make-up credit")
	End if
	This.util.audit("Makeup"; String($credit.creditCode); "IssueFromAttendance"; $actor; ""; "Open")
	var $res : Object:=This.util.ok()
	$res.credit:=$credit
	return $res
	
Function consume($creditID : Integer; $sessionID : Integer; $actor : Text) : Object
	var $credit : cs.MakeupCreditsEntity:=ds.MakeupCredits.get($creditID)
	If ($credit=Null)
		return This.util.fail("Make-up credit not found")
	End if
	If (String($credit.status)#"Open")
		return This.util.fail("Make-up credit is not open")
	End if
	var $session : cs.SessionsEntity:=ds.Sessions.get($sessionID)
	If ($session=Null)
		return This.util.fail("Consuming session not found")
	End if
	If ((Not($credit.expiresOn=!00-00-00!)) & ($session.sessionDate>$credit.expiresOn))
		return This.util.fail("Make-up credit has expired")
	End if
	START TRANSACTION
	$credit:=ds.MakeupCredits.get($creditID)
	If (String($credit.status)#"Open")
		CANCEL TRANSACTION
		return This.util.fail("Make-up credit is not open")
	End if
	$credit.status:="Consumed"
	$credit.consumedSessionID:=$sessionID
	$credit.consumedAtISO:=This.util.nowISO()
	var $st : Object:=$credit.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to consume make-up credit")
	End if
	This.util.audit("Makeup"; String($credit.creditCode); "Consume"; $actor; "Open"; "Consumed")
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.credit:=$credit
	return $res
