Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function isClosed($locationID : Integer; $d : Date) : Boolean
	var $rows : cs.ClosuresSelection:=ds.Closures.query("startDate <= :1 AND endDate >= :1"; $d)
	var $row : cs.ClosuresEntity
	For each ($row; $rows)
		If ((Num($row.locationID)=0) | (Num($row.locationID)=$locationID))
			return True
		End if
	End for each
	return False
	
Function isOnApprovedLeave($teacherID : Integer; $d : Date) : Boolean
	var $hit : cs.TeacherLeavesEntity:=ds.TeacherLeaves.query("teacherID = :1 AND status = :2 AND startDate <= :3 AND endDate >= :3"; $teacherID; "Approved"; $d).first()
	return ($hit#Null)
	
Function isQualified($teacherID : Integer; $subjectID : Integer) : Boolean
	var $hit : cs.TeacherSubjectsEntity:=ds.TeacherSubjects.query("teacherID = :1 AND subjectID = :2"; $teacherID; $subjectID).first()
	return ($hit#Null)
	
Function roomOccupyEnd($roomID : Integer; $endMin : Integer) : Integer
	var $room : cs.RoomsEntity:=ds.Rooms.get($roomID)
	var $setup : Integer:=0
	If ($room#Null)
		$setup:=Num($room.setupMinutes)
	End if
	return $endMin+$setup
	
Function studentIDsOf($sessionID : Integer) : Collection
	var $ids : Collection:=New collection
	var $seats : cs.SessionStudentsSelection:=ds.SessionStudents.query("sessionID = :1"; $sessionID)
	var $seat : cs.SessionStudentsEntity
	For each ($seat; $seats)
		$ids.push(Num($seat.studentID))
	End for each
	return $ids
	
Function weekMinutes($teacherID : Integer; $d : Date; $ignoreID : Integer) : Integer
	var $start : Date:=This.util.weekStart($d)
	var $end : Date:=This.util.addDays($start; 6)
	var $rows : cs.SessionsSelection:=ds.Sessions.query("teacherID = :1 AND sessionDate >= :2 AND sessionDate <= :3"; $teacherID; $start; $end)
	var $total : Integer:=0
	var $row : cs.SessionsEntity
	For each ($row; $rows)
		If ((Num($row.ID)#$ignoreID) & This.util.isOccupying(String($row.status)))
			$total:=$total+(Num($row.endMin)-Num($row.startMin))
		End if
	End for each
	return $total
	
Function conflictsFor($teacherID : Integer; $studentIDs : Collection; $roomID : Integer; $sessionDate : Date; $startMin : Integer; $endMin : Integer; $ignoreID : Integer) : Collection
	var $found : Collection:=New collection
	var $occupyEnd : Integer:=This.roomOccupyEnd($roomID; $endMin)
	var $rows : cs.SessionsSelection:=ds.Sessions.query("sessionDate = :1"; $sessionDate)
	var $row : cs.SessionsEntity
	For each ($row; $rows)
		If ((Num($row.ID)#$ignoreID) & This.util.isOccupying(String($row.status)))
			var $rowEnd : Integer:=This.roomOccupyEnd(Num($row.roomID); Num($row.endMin))
			If ((Num($row.teacherID)=$teacherID) & This.util.rangesOverlap($startMin; $endMin; Num($row.startMin); Num($row.endMin)))
				$found.push(New object("kind"; "teacher"; "sessionCode"; String($row.sessionCode); "sessionID"; Num($row.ID)))
			End if
			If ((Num($row.roomID)=$roomID) & This.util.rangesOverlap($startMin; $occupyEnd; Num($row.startMin); $rowEnd))
				$found.push(New object("kind"; "room"; "sessionCode"; String($row.sessionCode); "sessionID"; Num($row.ID)))
			End if
			If ($studentIDs#Null)
				var $sid : Integer
				For each ($sid; $studentIDs)
					var $seat : cs.SessionStudentsEntity:=ds.SessionStudents.query("sessionID = :1 AND studentID = :2"; Num($row.ID); $sid).first()
					If (($seat#Null) & This.util.rangesOverlap($startMin; $endMin; Num($row.startMin); Num($row.endMin)))
						$found.push(New object("kind"; "student"; "studentID"; $sid; "sessionCode"; String($row.sessionCode); "sessionID"; Num($row.ID)))
					End if
				End for each
			End if
		End if
	End for each
	return $found
	
Function preflight($p : Object; $ignoreID : Integer) : Object
	var $res : Object:=This.util.ok()
	$res.conflicts:=New collection
	var $teacherID : Integer:=This.util.safeInt($p.teacherID)
	var $subjectID : Integer:=This.util.safeInt($p.subjectID)
	var $roomID : Integer:=This.util.safeInt($p.roomID)
	var $locationID : Integer:=This.util.safeInt($p.locationID)
	var $startMin : Integer:=This.util.safeInt($p.startMin)
	var $endMin : Integer:=This.util.safeInt($p.endMin)
	var $d : Date:=$p.sessionDate
	If ($d=!00-00-00!)
		return This.util.fail("sessionDate is required")
	End if
	If ($endMin<=$startMin)
		return This.util.fail("Session end must be after start")
	End if
	var $teacher : cs.TeachersEntity:=ds.Teachers.get($teacherID)
	var $room : cs.RoomsEntity:=ds.Rooms.get($roomID)
	If (($teacher=Null) | ($room=Null) | (ds.Subjects.get($subjectID)=Null))
		return This.util.fail("Teacher, subject, and room are required")
	End if
	If (Not(Bool($teacher.isActive)))
		return This.util.fail("Teacher is not active")
	End if
	If (Not(Bool($room.isActive)))
		return This.util.fail("Room is not active")
	End if
	If (Not(This.isQualified($teacherID; $subjectID)))
		return This.util.fail("Teacher is not qualified for this subject")
	End if
	If (This.isOnApprovedLeave($teacherID; $d))
		return This.util.fail("Teacher is on approved leave")
	End if
	If (This.isClosed($locationID; $d))
		return This.util.fail("Location is closed on this date")
	End if
	var $students : Collection:=$p.studentIDs
	If ($students=Null)
		$students:=New collection
	End if
	var $cap : Integer:=This.util.safeInt($p.capacity)
	If ($cap<=0)
		$cap:=Num($room.capacity)
	End if
	If ($students.length>$cap)
		return This.util.fail("Class capacity exceeded")
	End if
	var $needsAccess : Boolean:=False
	var $sid : Integer
	For each ($sid; $students)
		var $pupil : cs.StudentsEntity:=ds.Students.get($sid)
		If (($pupil#Null) & Bool($pupil.needsAccessible) & Not(Bool($room.isAccessible)))
			$needsAccess:=True
		End if
	End for each
	If ($needsAccess)
		return This.util.fail("Room is not accessible for a pupil on this session")
	End if
	var $duration : Integer:=$endMin-$startMin
	var $capMin : Integer:=Num($teacher.weeklyMinuteCap)
	If ($capMin>0)
		var $used : Integer:=This.weekMinutes($teacherID; $d; $ignoreID)
		If (($used+$duration)>$capMin)
			return This.util.fail("Teacher weekly capacity exceeded")
		End if
	End if
	var $conflicts : Collection:=This.conflictsFor($teacherID; $students; $roomID; $d; $startMin; $endMin; $ignoreID)
	If ($conflicts.length>0)
		$res:=This.util.fail("Resource conflict")
		$res.conflicts:=$conflicts
		return $res
	End if
	return $res
	
Function insertSession($p : Object) : Object
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If (Length($key)>0)
		var $existing : cs.SessionsEntity:=ds.Sessions.query("idempotencyKey = :1"; $key).first()
		If ($existing#Null)
			var $again : Object:=This.util.ok()
			$again.session:=$existing
			$again.idempotent:=True
			return $again
		End if
	End if
	var $check : Object:=This.preflight($p; 0)
	If (Not(Bool($check.success)))
		return $check
	End if
	var $code : Text:=This.util.safeText($p.sessionCode)
	If (Length($code)=0)
		$code:=This.util.nextCode("SES"; ds.Sessions.getCount())
	End if
	If (ds.Sessions.query("sessionCode = :1"; $code).first()#Null)
		return This.util.fail("Duplicate sessionCode")
	End if
	var $session : cs.SessionsEntity:=ds.Sessions.new()
	$session.sessionCode:=$code
	$session.seriesID:=This.util.safeInt($p.seriesID)
	$session.sessionDate:=$p.sessionDate
	$session.startMin:=This.util.safeInt($p.startMin)
	$session.endMin:=This.util.safeInt($p.endMin)
	$session.subjectID:=This.util.safeInt($p.subjectID)
	$session.teacherID:=This.util.safeInt($p.teacherID)
	$session.originalTeacherID:=This.util.safeInt($p.originalTeacherID)
	$session.roomID:=This.util.safeInt($p.roomID)
	$session.locationID:=This.util.safeInt($p.locationID)
	$session.ensembleID:=This.util.safeInt($p.ensembleID)
	$session.status:=(Length(This.util.safeText($p.status))>0) ? This.util.safeText($p.status) : "Confirmed"
	$session.capacity:=This.util.safeInt($p.capacity)
	$session.resolutionKind:=This.util.safeText($p.resolutionKind)
	$session.resolvedFromID:=This.util.safeInt($p.resolvedFromID)
	$session.idempotencyKey:=$key
	$session.publishedAtISO:=This.util.nowISO()
	$session.notes:=This.util.safeText($p.notes)
	var $st : Object:=$session.save()
	If (Not(Bool($st.success)))
		return This.util.fail("Failed to save session")
	End if
	var $students : Collection:=$p.studentIDs
	If ($students=Null)
		$students:=New collection
	End if
	var $sid : Integer
	For each ($sid; $students)
		var $seat : cs.SessionStudentsEntity:=ds.SessionStudents.new()
		$seat.sessionID:=Num($session.ID)
		$seat.studentID:=$sid
		$seat.enrolmentID:=0
		$seat.seatStatus:="Expected"
		$st:=$seat.save()
		If (Not(Bool($st.success)))
			return This.util.fail("Failed to save session seat")
		End if
	End for each
	var $res : Object:=This.util.ok()
	$res.session:=$session
	$res.idempotent:=False
	return $res
	
Function confirmSession($p : Object) : Object
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If (Length($key)>0)
		var $existing : cs.SessionsEntity:=ds.Sessions.query("idempotencyKey = :1"; $key).first()
		If ($existing#Null)
			var $again : Object:=This.util.ok()
			$again.session:=$existing
			$again.idempotent:=True
			return $again
		End if
	End if
	var $check : Object:=This.preflight($p; 0)
	If (Not(Bool($check.success)))
		return $check
	End if
	START TRANSACTION
	var $made : Object:=This.insertSession($p)
	If (Bool($made.success))
		VALIDATE TRANSACTION
	Else
		CANCEL TRANSACTION
	End if
	return $made
	
Function expandSeries($seriesID : Integer) : Object
	var $series : cs.SeriesEntity:=ds.Series.get($seriesID)
	If ($series=Null)
		return This.util.fail("Series not found")
	End if
	var $term : cs.TermsEntity:=ds.Terms.get(Num($series.termID))
	If ($term=Null)
		return This.util.fail("Term not found")
	End if
	var $students : Collection:=New collection
	If (Num($series.studentID)>0)
		$students.push(Num($series.studentID))
	End if
	If (Num($series.ensembleID)>0)
		var $members : cs.EnsembleMembersSelection:=ds.EnsembleMembers.query("ensembleID = :1 AND status = :2"; Num($series.ensembleID); "Active")
		var $member : cs.EnsembleMembersEntity
		For each ($member; $members)
			$students.push(Num($member.studentID))
		End for each
	End if
	var $created : Integer:=0
	var $skipped : Integer:=0
	var $d : Date:=$term.startDate
	While ($d<=$term.endDate)
		If (This.util.weekdayOf($d)=Num($series.weekdayNum))
			var $already : cs.SessionsEntity:=ds.Sessions.query("seriesID = :1 AND sessionDate = :2"; $seriesID; $d).first()
			If ($already#Null)
				$skipped:=$skipped+1
			Else
				If (This.isClosed(Num($series.locationID); $d) | This.isOnApprovedLeave(Num($series.teacherID); $d))
					$skipped:=$skipped+1
				Else
					var $made : Object:=This.confirmSession(New object(\
						"sessionCode"; String($series.seriesCode)+"-"+Replace string(This.util.dateToISO($d); "-"; ""); \
						"seriesID"; $seriesID; \
						"sessionDate"; $d; \
						"startMin"; Num($series.startMin); \
						"endMin"; Num($series.endMin); \
						"subjectID"; Num($series.subjectID); \
						"teacherID"; Num($series.teacherID); \
						"roomID"; Num($series.roomID); \
						"locationID"; Num($series.locationID); \
						"ensembleID"; Num($series.ensembleID); \
						"studentIDs"; $students; \
						"status"; "Confirmed"; \
						"capacity"; $students.length; \
						"notes"; "Expanded from published series"\
					))
					If (Bool($made.success))
						$created:=$created+1
					Else
						$skipped:=$skipped+1
					End if
				End if
			End if
		End if
		$d:=This.util.addDays($d; 1)
	End while
	var $res : Object:=This.util.ok()
	$res.created:=$created
	$res.skipped:=$skipped
	return $res
	
Function expandAllPublished() : Object
	var $rows : cs.SeriesSelection:=ds.Series.query("status = :1"; "Published")
	var $created : Integer:=0
	var $row : cs.SeriesEntity
	For each ($row; $rows)
		var $one : Object:=This.expandSeries(Num($row.ID))
		If (Bool($one.success))
			$created:=$created+Num($one.created)
		End if
	End for each
	var $res : Object:=This.util.ok()
	$res.created:=$created
	return $res
