Class constructor
	This.util:=cs.AcademyUtil.new()
	This.prefsMgr:=cs.PreferencesManager.new()
	
Function academyDate() : Date
	return This.prefsMgr.academyDate(This.prefsMgr.load())
	
Function bind($form : Object)
	$form.dash:=This.dashboard()
	var $day : Date:=This.academyDate()
	$form.academyDateText:=This.util.dateToISO($day)
	$form.todayRows:=This.sessionRows($day; $day)
	$form.termRows:=This.sessionRows(!2027-01-11!; !2027-01-23!)
	$form.studentRows:=This.studentRows()
	$form.teacherRows:=This.teacherRows()
	$form.accountRows:=This.accountRows()
	$form.loanRows:=This.loanRows()
	$form.attendanceRows:=This.attendanceRows()
	$form.leaveRows:=This.leaveRows()
	$form.externalSummary:=This.externalSummary()
	$form.weekSummary:=This.weekSummary()
	If ($form.searchQuery=Null)
		$form.searchQuery:="Helena"
	End if
	$form.searchRows:=cs.SearchService.new().search(String($form.searchQuery))
	
Function weekSummary() : Text
	var $start : Date:=This.util.weekStart(This.academyDate())
	var $labels : Collection:=New collection("Mon"; "Tue"; "Wed"; "Thu"; "Fri"; "Sat"; "Sun")
	var $parts : Collection:=New collection
	var $i : Integer
	For ($i; 0; 6)
		var $n : Integer:=ds.Sessions.query("sessionDate = :1"; This.util.addDays($start; $i)).length
		$parts.push(String($labels[$i])+" "+String($n))
	End for
	return "This week  ·  "+$parts.join("    ")
	
Function dashboard() : Object
	var $day : Date:=This.academyDate()
	var $today : Integer:=ds.Sessions.query("sessionDate = :1"; $day).length
	var $openCredits : Integer:=ds.MakeupCredits.query("status = :1"; "Open").length
	var $openLoans : Integer:=ds.Loans.query("status = :1"; "OnLoan").length
	var $due : Real:=0
	var $inv : cs.InvoicesEntity
	For each ($inv; ds.Invoices.all())
		$due:=$due+Num($inv.balanceGBP)
	End for each
	return New object("todayCount"; $today; "studentCount"; ds.Students.getCount(); "openCredits"; $openCredits; "openLoans"; $openLoans; "balanceText"; String($due; "###,##0.00"); "houseText"; "Riverside House and Hill House")
	
Function sessionRows($from : Date; $until : Date) : Collection
	var $rows : Collection:=New collection
	var $sel : cs.SessionsSelection:=ds.Sessions.query("sessionDate >= :1 AND sessionDate <= :2"; $from; $until).orderBy("sessionDate asc, startMin asc")
	var $s : cs.SessionsEntity
	For each ($s; $sel)
		$rows.push(This.sessionRow($s))
	End for each
	return $rows
	
Function sessionRow($s : cs.SessionsEntity) : Object
	var $teacher : cs.TeachersEntity:=ds.Teachers.get(Num($s.teacherID))
	var $subject : cs.SubjectsEntity:=ds.Subjects.get(Num($s.subjectID))
	var $room : cs.RoomsEntity:=ds.Rooms.get(Num($s.roomID))
	var $names : Text:=""
	var $seat : cs.SessionStudentsEntity
	For each ($seat; ds.SessionStudents.query("sessionID = :1"; Num($s.ID)))
		var $pupil : cs.StudentsEntity:=ds.Students.get(Num($seat.studentID))
		If ($pupil#Null)
			If (Length($names)>0)
				$names:=$names+", "
			End if
			$names:=$names+This.util.personName(String($pupil.givenName); String($pupil.familyName))
		End if
	End for each
	return New object("sessionID"; Num($s.ID); "sessionCode"; String($s.sessionCode); "sessionDate"; This.util.dateToISO($s.sessionDate); "startText"; This.util.minutesToText(Num($s.startMin)); "endText"; This.util.minutesToText(Num($s.endMin)); "teacherName"; This.util.personName(String($teacher.givenName); String($teacher.familyName)); "subjectName"; String($subject.subjectName); "roomCode"; String($room.roomCode); "pupils"; $names; "status"; String($s.status); "resolution"; String($s.resolutionKind))
	
Function studentRows() : Collection
	var $rows : Collection:=New collection
	var $s : cs.StudentsEntity
	For each ($s; ds.Students.all().orderBy("familyName asc"))
		var $loc : cs.LocationsEntity:=ds.Locations.get(Num($s.locationID))
		$rows.push(New object("studentCode"; String($s.studentCode); "pupil"; This.util.personName(String($s.givenName); String($s.familyName)); "levelName"; String($s.levelName); "instrument"; String($s.primaryInstrument); "house"; String($loc.locationName); "access"; (Bool($s.needsAccessible) ? "Step-free" : "")))
	End for each
	return $rows
	
Function teacherRows() : Collection
	var $rows : Collection:=New collection
	var $t : cs.TeachersEntity
	For each ($t; ds.Teachers.all().orderBy("familyName asc"))
		var $subjects : Text:=""
		var $q : cs.TeacherSubjectsEntity
		For each ($q; ds.TeacherSubjects.query("teacherID = :1"; Num($t.ID)))
			var $sub : cs.SubjectsEntity:=ds.Subjects.get(Num($q.subjectID))
			If ($sub#Null)
				If (Length($subjects)>0)
					$subjects:=$subjects+", "
				End if
				$subjects:=$subjects+String($sub.subjectName)
			End if
		End for each
		$rows.push(New object("teacherCode"; String($t.teacherCode); "teacher"; This.util.personName(String($t.givenName); String($t.familyName)); "subjects"; $subjects; "cap"; String(Num($t.weeklyMinuteCap)); "kind"; String($t.employmentKind)))
	End for each
	return $rows
	
Function accountRows() : Collection
	var $rows : Collection:=New collection
	var $inv : cs.InvoicesEntity
	For each ($inv; ds.Invoices.all().orderBy("dueDate asc"))
		var $pupil : cs.StudentsEntity:=ds.Students.get(Num($inv.studentID))
		$rows.push(New object("invoiceID"; Num($inv.ID); "invoiceNumber"; String($inv.invoiceNumber); "pupil"; This.util.personName(String($pupil.givenName); String($pupil.familyName)); "status"; String($inv.status); "total"; String(Num($inv.totalGBP); "###0.00"); "balance"; String(Num($inv.balanceGBP); "###0.00"); "due"; This.util.dateToISO($inv.dueDate)))
	End for each
	return $rows
	
Function loanRows() : Collection
	var $rows : Collection:=New collection
	var $i : cs.InstrumentsEntity
	For each ($i; ds.Instruments.all().orderBy("instrumentCode asc"))
		$rows.push(New object("instrumentID"; Num($i.ID); "instrumentCode"; String($i.instrumentCode); "name"; String($i.instrumentName); "status"; String($i.status); "condition"; String($i.conditionCode); "value"; String(Num($i.replacementValueGBP); "###0")))
	End for each
	return $rows
	
Function attendanceRows() : Collection
	var $rows : Collection:=New collection
	var $a : cs.AttendanceRecordsEntity
	For each ($a; ds.AttendanceRecords.all().orderBy("ID desc"))
		var $pupil : cs.StudentsEntity:=ds.Students.get(Num($a.studentID))
		var $session : cs.SessionsEntity:=ds.Sessions.get(Num($a.sessionID))
		$rows.push(New object("attendanceID"; Num($a.ID); "pupil"; This.util.personName(String($pupil.givenName); String($pupil.familyName)); "sessionCode"; String($session.sessionCode); "mark"; String($a.markCode); "when"; String($a.recordedAtISO); "correction"; (Bool($a.isCorrection) ? "Correction" : "Original"); "note"; String($a.noteText)))
	End for each
	return $rows
	
Function leaveRows() : Collection
	var $rows : Collection:=New collection
	var $leave : cs.TeacherLeavesEntity:=ds.TeacherLeaves.query("idempotencyKey = :1"; "DEMO-HELENA-SICK").first()
	If ($leave=Null)
		return $rows
	End if
	var $pack : Object:=cs.LeaveService.new().proposeForLeave(Num($leave.ID))
	If ($pack.affected=Null)
		return $rows
	End if
	var $item : Object
	For each ($item; $pack.affected)
		var $subs : Text:=""
		var $sub : Object
		var $subID : Integer:=0
		If ($item.substitutes#Null)
			For each ($sub; $item.substitutes)
				If ($subID=0)
					$subID:=Num($sub.teacherID)
				End if
				If (Length($subs)>0)
					$subs:=$subs+", "
				End if
				$subs:=$subs+String($sub.teacherName)
			End for each
		End if
		var $pupils : Text:=""
		var $name : Text
		For each ($name; $item.students)
			If (Length($pupils)>0)
				$pupils:=$pupils+", "
			End if
			$pupils:=$pupils+$name
		End for each
		$rows.push(New object("sessionID"; Num($item.sessionID); "sessionCode"; String($item.sessionCode); "sessionDate"; String($item.sessionDate); "timeText"; String($item.startText)+"-"+String($item.endText); "pupils"; $pupils; "substitutes"; $subs; "substituteID"; $subID))
	End for each
	return $rows
	
Function reportHelenaLeave($actor : Text) : Object
	return cs.LeaveService.new().reportSickLeave(New object("teacherCode"; "T-HELENA"; "startDate"; !2027-01-19!; "endDate"; !2027-01-21!; "reasonText"; "Sick leave. Cover or credit the published lessons."; "actor"; $actor; "idempotencyKey"; "DEMO-HELENA-SICK"))
	
Function resolveSelected($form : Object; $action : Text; $actor : Text) : Object
	If ($form.selectedLeave=Null)
		return This.util.fail("Select an affected lesson first")
	End if
	var $p : Object:=New object("sessionID"; Num($form.selectedLeave.sessionID); "action"; $action; "actor"; $actor; "idempotencyKey"; "UI-"+$action+"-"+String($form.selectedLeave.sessionID))
	If ($action="substitute")
		$p.substituteID:=Num($form.selectedLeave.substituteID)
		If ($p.substituteID<=0)
			return This.util.fail("No qualified substitute is free for this lesson")
		End if
	End if
	If ($action="reschedule")
		return This.rescheduleSelected($form; $actor)
	End if
	return cs.LeaveService.new().applyResolution($p)
	
Function rescheduleSelected($form : Object; $actor : Text) : Object
	var $session : cs.SessionsEntity:=ds.Sessions.get(Num($form.selectedLeave.sessionID))
	If ($session=Null)
		return This.util.fail("Lesson not found")
	End if
	var $teacherID : Integer:=Num($form.selectedLeave.substituteID)
	If ($teacherID<=0)
		$teacherID:=Num($session.teacherID)
	End if
	var $d : Date:=!2027-01-22!
	var $tries : Integer:=0
	While ($tries<12)
		var $res : Object:=cs.LeaveService.new().applyResolution(New object("sessionID"; Num($session.ID); "action"; "reschedule"; "teacherID"; $teacherID; "roomID"; Num($session.roomID); "sessionDate"; $d; "startMin"; Num($session.startMin); "endMin"; Num($session.endMin); "actor"; $actor; "idempotencyKey"; "UI-reschedule-"+String($session.ID)))
		If (Bool($res.success))
			return $res
		End if
		$d:=This.util.addDays($d; 1)
		$tries:=$tries+1
	End while
	return This.util.fail("No free slot found in the next 12 days")
	
Function markAttendance($form : Object; $mark : Text; $actor : Text) : Object
	If ($form.selectedToday=Null)
		return This.util.fail("Select today's lesson first")
	End if
	var $ids : Collection:=cs.ScheduleService.new().studentIDsOf(Num($form.selectedToday.sessionID))
	If ($ids.length=0)
		return This.util.fail("This lesson has no pupils")
	End if
	return cs.AttendanceService.new().record(New object("sessionID"; Num($form.selectedToday.sessionID); "studentID"; Num($ids[0]); "markCode"; $mark; "noticeHours"; 48; "actor"; $actor; "noteText"; "Marked from the desk"))
	
Function correctAttendance($form : Object; $actor : Text) : Object
	If ($form.selectedAttendance=Null)
		return This.util.fail("Select an attendance row first")
	End if
	return cs.AttendanceService.new().correct(Num($form.selectedAttendance.attendanceID); "Late"; $actor; "Corrected from the desk")
	
Function takePayment($form : Object; $actor : Text) : Object
	If ($form.selectedAccount=Null)
		return This.util.fail("Select an invoice first")
	End if
	return cs.FinanceService.new().recordPayment(New object("invoiceID"; Num($form.selectedAccount.invoiceID); "amountGBP"; 20; "paidOn"; This.academyDate(); "methodName"; "Bank"; "idempotencyKey"; "UI-PAY-"+String($form.selectedAccount.invoiceID)+"-"+String(ds.Payments.getCount()); "actor"; $actor))
	
Function adjustInvoice($form : Object; $actor : Text) : Object
	If ($form.selectedAccount=Null)
		return This.util.fail("Select an invoice first")
	End if
	return cs.FinanceService.new().correctInvoice(Num($form.selectedAccount.invoiceID); -5; "Desk adjustment"; $actor)
	
Function externalSummary() : Text
	var $snap : cs.ApiSnapshotsEntity:=ds.ApiSnapshots.all().orderBy("ID desc").first()
	If ($snap=Null)
		return "No external snapshot yet. Refresh to call Nager.Date, Nominatim, and Open-Meteo. The timetable does not depend on them."
	End if
	return String($snap.providerName)+"  "+String($snap.cacheKey)+"  HTTP "+String(Num($snap.httpStatus))
	
Function refreshExternal() : Text
	var $ext : cs.ExternalService:=cs.ExternalService.new()
	var $hol : Object:=$ext.importPublicHolidays(2027)
	var $riv : cs.LocationsEntity:=ds.Locations.query("locationCode = :1"; "LOC-RIV").first()
	var $geo : Object:=$ext.geocodeLocation(Num($riv.ID))
	var $wx : Object:=$ext.courtyardForecast(Num($riv.ID))
	return "Holidays "+String($hol.imported)+" ("+String($hol.mode)+"). Geocode "+String($geo.mode)+". Courtyard "+String($wx.mode)+" "+String($wx.advice)
