Class constructor
	This.util:=cs.AcademyUtil.new()
	This.schedule:=cs.ScheduleService.new()
	
Function reportSickLeave($p : Object) : Object
	var $teacher : cs.TeachersEntity:=ds.Teachers.get(This.util.safeInt($p.teacherID))
	If ($teacher=Null)
		var $byCode : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; This.util.safeText($p.teacherCode)).first()
		$teacher:=$byCode
	End if
	If ($teacher=Null)
		return This.util.fail("Teacher not found")
	End if
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If (Length($key)>0)
		var $existing : cs.TeacherLeavesEntity:=ds.TeacherLeaves.query("idempotencyKey = :1"; $key).first()
		If ($existing#Null)
			var $again : Object:=This.proposeForLeave(Num($existing.ID))
			$again.idempotent:=True
			$again.leave:=$existing
			return $again
		End if
	End if
	var $start : Date:=$p.startDate
	var $end : Date:=$p.endDate
	If (($start=!00-00-00!) | ($end=!00-00-00!) | ($end<$start))
		return This.util.fail("A valid leave range is required")
	End if
	START TRANSACTION
	var $leave : cs.TeacherLeavesEntity:=ds.TeacherLeaves.new()
	$leave.teacherID:=Num($teacher.ID)
	$leave.leaveKind:="Sick"
	$leave.status:="Approved"
	$leave.startDate:=$start
	$leave.endDate:=$end
	$leave.reasonText:=This.util.safeText($p.reasonText)
	$leave.reportedAtISO:=This.util.nowISO()
	$leave.approvedBy:=(Length(This.util.safeText($p.actor))>0) ? This.util.safeText($p.actor) : "School administrator"
	$leave.idempotencyKey:=$key
	var $st : Object:=$leave.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save leave")
	End if
	This.util.audit("Leave"; String($teacher.teacherCode); "ReportSick"; String($leave.approvedBy); ""; This.util.dateToISO($start)+" to "+This.util.dateToISO($end))
	VALIDATE TRANSACTION
	var $res : Object:=This.proposeForLeave(Num($leave.ID))
	$res.leave:=$leave
	$res.idempotent:=False
	return $res
	
Function proposeForLeave($leaveID : Integer) : Object
	var $leave : cs.TeacherLeavesEntity:=ds.TeacherLeaves.get($leaveID)
	If ($leave=Null)
		return This.util.fail("Leave not found")
	End if
	var $sessions : cs.SessionsSelection:=ds.Sessions.query("teacherID = :1 AND sessionDate >= :2 AND sessionDate <= :3 AND status = :4"; Num($leave.teacherID); $leave.startDate; $leave.endDate; "Confirmed")
	var $affected : Collection:=New collection
	var $session : cs.SessionsEntity
	For each ($session; $sessions)
		$affected.push(This.proposeForSession(Num($session.ID)))
	End for each
	var $res : Object:=This.util.ok()
	$res.affected:=$affected
	$res.affectedCount:=$affected.length
	return $res
	
Function proposeForSession($sessionID : Integer) : Object
	var $session : cs.SessionsEntity:=ds.Sessions.get($sessionID)
	If ($session=Null)
		return This.util.fail("Session not found")
	End if
	var $students : Collection:=This.schedule.studentIDsOf($sessionID)
	var $names : Collection:=New collection
	var $needsAccess : Boolean:=False
	var $sid : Integer
	For each ($sid; $students)
		var $pupil : cs.StudentsEntity:=ds.Students.get($sid)
		If ($pupil#Null)
			$names.push(This.util.personName(String($pupil.givenName); String($pupil.familyName)))
			If (Bool($pupil.needsAccessible))
				$needsAccess:=True
			End if
		End if
	End for each
	var $subs : Collection:=New collection
	var $qualified : cs.TeacherSubjectsSelection:=ds.TeacherSubjects.query("subjectID = :1"; Num($session.subjectID))
	var $q : cs.TeacherSubjectsEntity
	For each ($q; $qualified)
		If (Num($q.teacherID)#Num($session.teacherID))
			var $teacher : cs.TeachersEntity:=ds.Teachers.get(Num($q.teacherID))
			If (($teacher#Null) & Bool($teacher.isActive))
				If (Not(This.schedule.isOnApprovedLeave(Num($teacher.ID); $session.sessionDate)))
					var $conflicts : Collection:=This.schedule.conflictsFor(Num($teacher.ID); $students; Num($session.roomID); $session.sessionDate; Num($session.startMin); Num($session.endMin); $sessionID)
					var $teacherConflict : Boolean:=False
					var $c : Object
					For each ($c; $conflicts)
						If (String($c.kind)="teacher")
							$teacherConflict:=True
						End if
					End for each
					var $duration : Integer:=Num($session.endMin)-Num($session.startMin)
					var $used : Integer:=This.schedule.weekMinutes(Num($teacher.ID); $session.sessionDate; 0)
					var $withinCap : Boolean:=((Num($teacher.weeklyMinuteCap)=0) | (($used+$duration)<=Num($teacher.weeklyMinuteCap)))
					If (Not($teacherConflict) & $withinCap)
						var $sameHouse : Boolean:=(Num($teacher.homeLocationID)=Num($session.locationID))
						$subs.push(New object(\
							"teacherID"; Num($teacher.ID); \
							"teacherCode"; String($teacher.teacherCode); \
							"teacherName"; This.util.personName(String($teacher.givenName); String($teacher.familyName)); \
							"sameHouse"; $sameHouse; \
							"weekMinutes"; $used\
						))
					End if
				End if
			End if
		End if
	End for each
	var $rooms : Collection:=New collection
	var $roomRows : cs.RoomsSelection:=ds.Rooms.query("isActive = :1"; True)
	var $room : cs.RoomsEntity
	For each ($room; $roomRows)
		var $roomOK : Boolean:=True
		If ($needsAccess & Not(Bool($room.isAccessible)))
			$roomOK:=False
		End if
		If (Num($room.capacity)<$students.length)
			$roomOK:=False
		End if
		If ($roomOK)
			var $roomConflicts : Collection:=This.schedule.conflictsFor(Num($session.teacherID); New collection; Num($room.ID); $session.sessionDate; Num($session.startMin); Num($session.endMin); $sessionID)
			var $blocked : Boolean:=False
			var $rc : Object
			For each ($rc; $roomConflicts)
				If (String($rc.kind)="room")
					$blocked:=True
				End if
			End for each
			If (Not($blocked))
				$rooms.push(New object(\
					"roomID"; Num($room.ID); \
					"roomCode"; String($room.roomCode); \
					"roomName"; String($room.roomName); \
					"sameHouse"; (Num($room.locationID)=Num($session.locationID)); \
					"capacity"; Num($room.capacity)\
				))
			End if
		End if
	End for each
	var $teacherRow : cs.TeachersEntity:=ds.Teachers.get(Num($session.teacherID))
	var $subject : cs.SubjectsEntity:=ds.Subjects.get(Num($session.subjectID))
	return New object(\
		"success"; True; \
		"sessionID"; $sessionID; \
		"sessionCode"; String($session.sessionCode); \
		"sessionDate"; This.util.dateToISO($session.sessionDate); \
		"startText"; This.util.minutesToText(Num($session.startMin)); \
		"endText"; This.util.minutesToText(Num($session.endMin)); \
		"teacherName"; This.util.personName(String($teacherRow.givenName); String($teacherRow.familyName)); \
		"subjectName"; String($subject.subjectName); \
		"students"; $names; \
		"studentIDs"; $students; \
		"substitutes"; $subs; \
		"rooms"; $rooms\
	)
	
Function applyResolution($p : Object) : Object
	var $session : cs.SessionsEntity:=ds.Sessions.get(This.util.safeInt($p.sessionID))
	If ($session=Null)
		return This.util.fail("Session not found")
	End if
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If ((Length($key)>0) & (String($session.idempotencyKey)=$key) & (Length(String($session.resolutionKind))>0))
		var $again : Object:=This.util.ok()
		$again.session:=$session
		$again.idempotent:=True
		return $again
	End if
	var $action : Text:=This.util.safeText($p.action)
	var $actor : Text:=(Length(This.util.safeText($p.actor))>0) ? This.util.safeText($p.actor) : "School administrator"
	Case of
		: ($action="substitute")
			return This._assignSubstitute($session; $p; $actor; $key)
		: ($action="reschedule")
			return This._reschedule($session; $p; $actor; $key)
		: ($action="makeup")
			return This._toMakeup($session; $p; $actor; $key)
		Else
			return This.util.fail("Unknown resolution action")
	End case
	
Function _assignSubstitute($session : cs.SessionsEntity; $p : Object; $actor : Text; $key : Text) : Object
	var $subID : Integer:=This.util.safeInt($p.substituteID)
	var $roomID : Integer:=This.util.safeInt($p.roomID)
	If ($roomID<=0)
		$roomID:=Num($session.roomID)
	End if
	var $students : Collection:=This.schedule.studentIDsOf(Num($session.ID))
	var $check : Object:=This.schedule.preflight(New object(\
		"teacherID"; $subID; \
		"subjectID"; Num($session.subjectID); \
		"roomID"; $roomID; \
		"locationID"; Num($session.locationID); \
		"sessionDate"; $session.sessionDate; \
		"startMin"; Num($session.startMin); \
		"endMin"; Num($session.endMin); \
		"studentIDs"; $students; \
		"capacity"; Num($session.capacity)\
	); Num($session.ID))
	If (Not(Bool($check.success)))
		return $check
	End if
	START TRANSACTION
	var $before : Text:=String($session.teacherID)
	If (Num($session.originalTeacherID)=0)
		$session.originalTeacherID:=Num($session.teacherID)
	End if
	$session.teacherID:=$subID
	$session.roomID:=$roomID
	$session.resolutionKind:="Substitute"
	$session.idempotencyKey:=$key
	var $st : Object:=$session.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to assign substitute")
	End if
	This.util.audit("Session"; String($session.sessionCode); "Substitute"; $actor; $before; String($subID))
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.session:=$session
	return $res
	
Function _reschedule($session : cs.SessionsEntity; $p : Object; $actor : Text; $key : Text) : Object
	var $students : Collection:=This.schedule.studentIDsOf(Num($session.ID))
	var $teacherID : Integer:=This.util.safeInt($p.teacherID)
	If ($teacherID<=0)
		$teacherID:=Num($session.teacherID)
	End if
	var $roomID : Integer:=This.util.safeInt($p.roomID)
	If ($roomID<=0)
		$roomID:=Num($session.roomID)
	End if
	var $newDate : Date:=$p.sessionDate
	var $check : Object:=This.schedule.preflight(New object(\
		"teacherID"; $teacherID; \
		"subjectID"; Num($session.subjectID); \
		"roomID"; $roomID; \
		"locationID"; Num($session.locationID); \
		"sessionDate"; $newDate; \
		"startMin"; This.util.safeInt($p.startMin); \
		"endMin"; This.util.safeInt($p.endMin); \
		"studentIDs"; $students; \
		"capacity"; Num($session.capacity)\
	); Num($session.ID))
	If (Not(Bool($check.success)))
		return $check
	End if
	START TRANSACTION
	var $made : Object:=This.schedule.insertSession(New object(\
		"sessionCode"; String($session.sessionCode)+"-R"; \
		"seriesID"; Num($session.seriesID); \
		"sessionDate"; $newDate; \
		"startMin"; This.util.safeInt($p.startMin); \
		"endMin"; This.util.safeInt($p.endMin); \
		"subjectID"; Num($session.subjectID); \
		"teacherID"; $teacherID; \
		"originalTeacherID"; Num($session.originalTeacherID); \
		"roomID"; $roomID; \
		"locationID"; Num($session.locationID); \
		"ensembleID"; Num($session.ensembleID); \
		"studentIDs"; $students; \
		"status"; "Confirmed"; \
		"capacity"; Num($session.capacity); \
		"resolutionKind"; "RescheduledTo"; \
		"resolvedFromID"; Num($session.ID); \
		"notes"; "Rescheduled from "+String($session.sessionCode)\
	))
	If (Not(Bool($made.success)))
		CANCEL TRANSACTION
		return $made
	End if
	$session.status:="Rescheduled"
	$session.resolutionKind:="Rescheduled"
	$session.idempotencyKey:=$key
	var $st : Object:=$session.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to mark original session rescheduled")
	End if
	This.util.audit("Session"; String($session.sessionCode); "Reschedule"; $actor; "Confirmed"; "Rescheduled")
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.session:=$session
	$res.replacement:=$made.session
	return $res
	
Function _toMakeup($session : cs.SessionsEntity; $p : Object; $actor : Text; $key : Text) : Object
	var $policy : cs.PoliciesEntity:=ds.Policies.query("isActive = :1"; True).first()
	If (($policy=Null) | Not(Bool($policy.teacherCancelMakesCredit)))
		return This.util.fail("Policy does not allow a make-up credit for teacher cancellation")
	End if
	var $students : Collection:=This.schedule.studentIDsOf(Num($session.ID))
	START TRANSACTION
	var $issued : Collection:=New collection
	var $sid : Integer
	For each ($sid; $students)
		var $prior : cs.MakeupCreditsEntity:=ds.MakeupCredits.query("sourceSessionID = :1 AND studentID = :2"; Num($session.ID); $sid).first()
		If ($prior=Null)
			var $credit : cs.MakeupCreditsEntity:=ds.MakeupCredits.new()
			$credit.creditCode:=This.util.nextCode("MUC"; ds.MakeupCredits.getCount())
			$credit.studentID:=$sid
			$credit.sourceSessionID:=Num($session.ID)
			$credit.policyCode:=String($policy.policyCode)
			$credit.status:="Open"
			$credit.issuedAtISO:=This.util.nowISO()
			$credit.expiresOn:=This.util.addDays($session.sessionDate; Num($policy.creditValidDays))
			$credit.idempotencyKey:=$key+"-"+String($sid)
			var $st : Object:=$credit.save()
			If (Not(Bool($st.success)))
				CANCEL TRANSACTION
				return This.util.fail("Failed to issue make-up credit")
			End if
			$issued.push($credit)
			This.util.audit("Makeup"; String($credit.creditCode); "Issue"; $actor; ""; "Open")
		End if
	End for each
	$session.status:="Cancelled"
	$session.cancellationReason:="TeacherSick"
	$session.resolutionKind:="Makeup"
	$session.idempotencyKey:=$key
	var $saved : Object:=$session.save()
	If (Not(Bool($saved.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to cancel session")
	End if
	This.util.audit("Session"; String($session.sessionCode); "Makeup"; $actor; "Confirmed"; "Cancelled")
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.session:=$session
	$res.credits:=$issued
	return $res
