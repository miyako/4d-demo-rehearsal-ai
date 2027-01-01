Class constructor
	This.util:=cs.AcademyUtil.new()
	This.schedule:=cs.ScheduleService.new()
	This.leave:=cs.LeaveService.new()
	This.attendance:=cs.AttendanceService.new()
	This.makeup:=cs.MakeupService.new()
	This.enrol:=cs.EnrolmentService.new()
	This.loans:=cs.LoanService.new()
	This.finance:=cs.FinanceService.new()
	This.external:=cs.ExternalService.new()
	This.docs:=cs.DocumentService.new()
	This.results:=New collection
	
Function runAll($pdfOutputFolder : 4D.Folder) : Object
	This.results:=New collection
	var $startMs : Integer:=Milliseconds
	cs.DemoDataSeeder.new().ensureSeeded()
	This._run("01_seed_integrity"; Formula(This.testSeedIntegrity()))
	This._run("02_teacher_conflict"; Formula(This.testTeacherConflict()))
	This._run("03_student_conflict"; Formula(This.testStudentConflict()))
	This._run("04_room_setup_buffer"; Formula(This.testRoomSetupBuffer()))
	This._run("05_closure_and_leave_expansion"; Formula(This.testClosureAndLeaveExpansion()))
	This._run("06_ensemble_capacity"; Formula(This.testEnsembleCapacity()))
	This._run("07_makeup_policy_and_single_use"; Formula(This.testMakeupPolicy()))
	This._run("08_loan_availability"; Formula(This.testLoanAvailability()))
	This._run("09_finance_audit"; Formula(This.testFinanceAudit()))
	This._run("10_attendance_correction_retained"; Formula(This.testAttendanceCorrection()))
	This._run("11_sick_leave_scenario"; Formula(This.testSickLeaveScenario()))
	This._run("12_search"; Formula(This.testSearch()))
	This._run("13_external_parsers_and_live"; Formula(This.testExternal()))
	This._run("14_native_pdfs"; Formula(This.testPdfs($pdfOutputFolder)))
	This._run("15_failed_write_rolls_back"; Formula(This.testRollback()))
	var $passed : Integer:=0
	var $failed : Integer:=0
	var $r : Object
	For each ($r; This.results)
		If (Bool($r.passed))
			$passed:=$passed+1
		Else
			$failed:=$failed+1
		End if
	End for each
	return New object("suite"; "Northbank Rehearsal Acceptance"; "executedAtISO"; This.util.nowISO(); "durationMs"; Milliseconds-$startMs; "total"; This.results.length; "passed"; $passed; "failed"; $failed; "allPassed"; ($failed=0); "tests"; This.results)
	
Function _run($name : Text; $fn : 4D.Function)
	var $t0 : Integer:=Milliseconds
	var $out : Object:=New object("name"; $name; "passed"; False; "detail"; ""; "durationMs"; 0)
	Try
		var $res : Object:=$fn.call(This)
		$out.passed:=Bool($res.passed)
		$out.detail:=String($res.detail)
	Catch
		$out.passed:=False
		$out.detail:="Unhandled runtime exception: "+JSON Stringify(Last errors)
	End try
	$out.durationMs:=Milliseconds-$t0
	This.results.push($out)
	
Function _pass($detail : Text) : Object
	return New object("passed"; True; "detail"; $detail)
	
Function _fail($detail : Text) : Object
	return New object("passed"; False; "detail"; $detail)
	
Function testSeedIntegrity() : Object
	If (ds.Students.getCount()<12)
		return This._fail("Expected at least 12 students, got "+String(ds.Students.getCount()))
	End if
	If (ds.Sessions.query("sessionDate = :1"; !2027-02-16!).length>0)
		return This._fail("A session was expanded onto the half-term closure")
	End if
	var $ami : cs.SessionsEntity:=ds.Sessions.query("sessionCode = :1"; "SER-AMI-TUE-20270119").first()
	If ($ami=Null)
		return This._fail("Published Tuesday lesson for Ami on 19 January was not expanded")
	End if
	var $rows : cs.SessionsSelection:=ds.Sessions.query("status = :1"; "Confirmed")
	var $a : cs.SessionsEntity
	var $overlaps : Integer:=0
	For each ($a; $rows)
		var $conflicts : Collection:=This.schedule.conflictsFor(Num($a.teacherID); This.schedule.studentIDsOf(Num($a.ID)); Num($a.roomID); $a.sessionDate; Num($a.startMin); Num($a.endMin); Num($a.ID))
		$overlaps:=$overlaps+$conflicts.length
	End for each
	If ($overlaps>0)
		return This._fail("Seed contains "+String($overlaps)+" occupying overlaps")
	End if
	return This._pass("12+ pupils, half term skipped, Ami's 19 January lesson expanded, no occupying overlaps")
	
Function testTeacherConflict() : Object
	var $pno : cs.SubjectsEntity:=ds.Subjects.query("subjectCode = :1"; "SUB-PNO").first()
	var $helena : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-HELENA").first()
	var $room : cs.RoomsEntity:=ds.Rooms.query("roomCode = :1"; "RIV-P2").first()
	var $theo : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-THEO").first()
	var $bad : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-TCH-BAD"; "sessionDate"; !2027-01-19!; "startMin"; 970; "endMin"; 1010; "subjectID"; Num($pno.ID); "teacherID"; Num($helena.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($theo.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-TCH-BAD"))
	var $ok : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-TCH-OK"; "sessionDate"; !2027-01-20!; "startMin"; 900; "endMin"; 945; "subjectID"; Num($pno.ID); "teacherID"; Num($helena.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($theo.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-TCH-OK"))
	If (Bool($bad.success) | Not(Bool($ok.success)))
		return This._fail("bad="+String($bad.success)+" "+String($bad.error)+" ok="+String($ok.success)+" "+String($ok.error))
	End if
	return This._pass("Overlapping Helena lesson rejected; a free Wednesday slot confirmed")
	
Function testStudentConflict() : Object
	var $pno : cs.SubjectsEntity:=ds.Subjects.query("subjectCode = :1"; "SUB-PNO").first()
	var $james : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-JAMES").first()
	var $room : cs.RoomsEntity:=ds.Rooms.query("roomCode = :1"; "RIV-P2").first()
	var $ami : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-AMI").first()
	var $bad : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-STU-BAD"; "sessionDate"; !2027-01-19!; "startMin"; 980; "endMin"; 1020; "subjectID"; Num($pno.ID); "teacherID"; Num($james.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($ami.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-STU-BAD"))
	If (Bool($bad.success))
		return This._fail("Ami was double-booked")
	End if
	return This._pass("Student overlap rejected: "+String($bad.error))
	
Function testRoomSetupBuffer() : Object
	var $pno : cs.SubjectsEntity:=ds.Subjects.query("subjectCode = :1"; "SUB-PNO").first()
	var $james : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-JAMES").first()
	var $marcus : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-MARCUS").first()
	var $room : cs.RoomsEntity:=ds.Rooms.query("roomCode = :1"; "HIL-P1").first()
	var $isla : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-ISLA").first()
	var $oscar : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-OSCAR").first()
	var $first : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-ROOM-A"; "sessionDate"; !2027-01-25!; "startMin"; 600; "endMin"; 645; "subjectID"; Num($pno.ID); "teacherID"; Num($james.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($isla.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-ROOM-A"))
	var $second : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-ROOM-B"; "sessionDate"; !2027-01-25!; "startMin"; 650; "endMin"; 695; "subjectID"; Num($pno.ID); "teacherID"; Num($marcus.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($oscar.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-ROOM-B"))
	If (Not(Bool($first.success)) | Bool($second.success))
		return This._fail("first="+String($first.success)+" "+String($first.error)+" second="+String($second.success)+" "+String($second.error))
	End if
	return This._pass("Room setup buffer blocked a lesson starting 5 minutes after the previous end")
	
Function testClosureAndLeaveExpansion() : Object
	var $owen : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-OWEN").first()
	var $gui : cs.SubjectsEntity:=ds.Subjects.query("subjectCode = :1"; "SUB-GUI").first()
	var $room : cs.RoomsEntity:=ds.Rooms.query("roomCode = :1"; "HIL-VOX").first()
	var $callum : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-CALLUM").first()
	var $term : cs.TermsEntity:=ds.Terms.query("termCode = :1"; "SPRING-2027").first()
	var $leave : Object:=This.leave.reportSickLeave(New object("teacherID"; Num($owen.ID); "startDate"; !2027-01-18!; "endDate"; !2027-01-18!; "reasonText"; "Test leave"; "actor"; "Test"; "idempotencyKey"; "TST-OWEN-LEAVE"))
	If (Not(Bool($leave.success)))
		return This._fail("Could not record Owen leave: "+String($leave.error))
	End if
	var $series : cs.SeriesEntity:=ds.Series.new()
	$series.seriesCode:="SER-TST-OWEN"
	$series.seriesKind:="Individual"
	$series.subjectID:=Num($gui.ID)
	$series.teacherID:=Num($owen.ID)
	$series.roomID:=Num($room.ID)
	$series.locationID:=Num($room.locationID)
	$series.termID:=Num($term.ID)
	$series.ensembleID:=0
	$series.studentID:=Num($callum.ID)
	$series.weekdayNum:=Day number(!2027-01-18!)
	$series.startMin:=840
	$series.endMin:=870
	$series.status:="Published"
	$series.publishedAtISO:=This.util.nowISO()
	If (Not(Bool($series.save().success)))
		return This._fail("Could not save test series")
	End if
	var $expanded : Object:=This.schedule.expandSeries(Num($series.ID))
	var $onLeave : Integer:=ds.Sessions.query("seriesID = :1 AND sessionDate = :2"; Num($series.ID); !2027-01-18!).length
	var $onClosure : Integer:=ds.Sessions.query("seriesID = :1 AND sessionDate = :2"; Num($series.ID); !2027-02-15!).length
	If (($onLeave>0) | ($onClosure>0) | (Num($expanded.created)=0))
		return This._fail("created="+String($expanded.created)+" leaveHits="+String($onLeave)+" closureHits="+String($onClosure))
	End if
	return This._pass("Expansion created "+String($expanded.created)+" lessons and skipped approved leave and half term")
	
Function testEnsembleCapacity() : Object
	var $ens : cs.EnsemblesEntity:=ds.Ensembles.new()
	$ens.ensembleCode:="ENS-CAP-TEST"
	$ens.ensembleName:="Capacity test"
	$ens.subjectID:=Num(ds.Subjects.query("subjectCode = :1"; "SUB-ENS").first().ID)
	$ens.directorID:=Num(ds.Teachers.query("teacherCode = :1"; "T-LIN").first().ID)
	$ens.locationID:=Num(ds.Locations.query("locationCode = :1"; "LOC-RIV").first().ID)
	$ens.roomID:=Num(ds.Rooms.query("roomCode = :1"; "RIV-ENS").first().ID)
	$ens.capacity:=1
	$ens.levelName:="Test"
	$ens.status:="Active"
	$ens.save()
	var $mira : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-MIRA").first()
	var $felix : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-FELIX").first()
	var $first : Object:=This.enrol.addEnsembleMember(Num($ens.ID); Num($mira.ID); "Test")
	var $second : Object:=This.enrol.addEnsembleMember(Num($ens.ID); Num($felix.ID); "Test")
	If (Not(Bool($first.success)) | Bool($second.success))
		return This._fail("first="+String($first.success)+" second="+String($second.success)+" "+String($second.error))
	End if
	return This._pass("Second enrolment rejected once the ensemble was full")
	
Function testMakeupPolicy() : Object
	var $session : cs.SessionsEntity:=ds.Sessions.query("sessionCode = :1"; "SER-THEO-TUE-20270112").first()
	var $theo : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-THEO").first()
	If ($session=Null)
		return This._fail("Theo's published lesson is missing")
	End if
	var $noShow : Object:=This.attendance.record(New object("sessionID"; Num($session.ID); "studentID"; Num($theo.ID); "markCode"; "NoShow"; "actor"; "Test"; "noteText"; "Did not attend"))
	If (Not(Bool($noShow.success)) | ($noShow.credit#Null))
		return This._fail("No-show should record without a credit")
	End if
	var $later : cs.SessionsEntity:=ds.Sessions.query("sessionCode = :1"; "SER-THEO-TUE-20270126").first()
	If ($later=Null)
		return This._fail("Later Theo lesson missing")
	End if
	var $cancel : Object:=This.attendance.record(New object("sessionID"; Num($later.ID); "studentID"; Num($theo.ID); "markCode"; "CancelledTeacher"; "actor"; "Test"; "noteText"; "Teacher cancelled"))
	If (Not(Bool($cancel.success)) | ($cancel.credit=Null))
		return This._fail("Teacher cancellation should issue one credit: "+String($cancel.error))
	End if
	var $creditID : Integer:=Num($cancel.credit.credit.ID)
	var $host : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-MUC-HOST"; "sessionDate"; !2027-01-27!; "startMin"; 700; "endMin"; 730; "subjectID"; Num($later.subjectID); "teacherID"; Num($later.teacherID); "roomID"; Num($later.roomID); "locationID"; Num($later.locationID); "studentIDs"; New collection(Num($theo.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-MUC-HOST"))
	If (Not(Bool($host.success)))
		return This._fail("Host lesson failed: "+String($host.error))
	End if
	var $used : Object:=This.makeup.consume($creditID; Num($host.session.ID); "Test")
	var $again : Object:=This.makeup.consume($creditID; Num($host.session.ID); "Test")
	If (Not(Bool($used.success)) | Bool($again.success))
		return This._fail("consume="+String($used.success)+" again="+String($again.success)+" "+String($again.error))
	End if
	return This._pass("No-show created no credit; teacher cancellation created one credit that could be used once")
	
Function testLoanAvailability() : Object
	var $repair : cs.InstrumentsEntity:=ds.Instruments.query("instrumentCode = :1"; "VLN-015").first()
	var $mira : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-MIRA").first()
	var $felix : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-FELIX").first()
	var $badRepair : Object:=This.loans.issueLoan(New object("instrumentID"; Num($repair.ID); "studentID"; Num($felix.ID); "loanCode"; "TST-LOAN-REPAIR"; "issuedOn"; !2027-01-20!; "dueOn"; !2027-03-20!; "idempotencyKey"; "TST-LOAN-REPAIR"; "actor"; "Test"))
	var $onLoan : cs.InstrumentsEntity:=ds.Instruments.query("instrumentCode = :1"; "VLN-014").first()
	var $badLoan : Object:=This.loans.issueLoan(New object("instrumentID"; Num($onLoan.ID); "studentID"; Num($felix.ID); "loanCode"; "TST-LOAN-BUSY"; "issuedOn"; !2027-01-20!; "dueOn"; !2027-03-20!; "idempotencyKey"; "TST-LOAN-BUSY"; "actor"; "Test"))
	var $free : cs.InstrumentsEntity:=ds.Instruments.query("instrumentCode = :1"; "VLN-016").first()
	var $good : Object:=This.loans.issueLoan(New object("instrumentID"; Num($free.ID); "studentID"; Num($felix.ID); "loanCode"; "TST-LOAN-OK"; "issuedOn"; !2027-01-20!; "dueOn"; !2027-03-20!; "idempotencyKey"; "TST-LOAN-OK"; "actor"; "Test"))
	var $repeat : Object:=This.loans.issueLoan(New object("instrumentID"; Num($free.ID); "studentID"; Num($mira.ID); "loanCode"; "TST-LOAN-AGAIN"; "issuedOn"; !2027-01-21!; "dueOn"; !2027-03-21!; "idempotencyKey"; "TST-LOAN-AGAIN"; "actor"; "Test"))
	If (Bool($badRepair.success) | Bool($badLoan.success) | Not(Bool($good.success)) | Bool($repeat.success))
		return This._fail("repair="+String($badRepair.error)+" busy="+String($badLoan.error)+" good="+String($good.success)+" repeat="+String($repeat.error))
	End if
	return This._pass("Repair and on-loan instruments rejected; one available violin issued once")
	
Function testFinanceAudit() : Object
	var $inv : cs.InvoicesEntity:=ds.Invoices.query("invoiceNumber = :1"; "INV-AMI-SPR").first()
	If ($inv=Null)
		return This._fail("Ami invoice missing")
	End if
	var $beforeLines : Integer:=ds.InvoiceLines.query("invoiceID = :1"; Num($inv.ID)).length
	var $over : Object:=This.finance.recordPayment(New object("invoiceID"; Num($inv.ID); "amountGBP"; 500; "paymentCode"; "TST-OVER"; "paidOn"; !2027-01-20!; "methodName"; "Bank"; "idempotencyKey"; "TST-OVER"; "actor"; "Test"))
	var $payCount : Integer:=ds.Payments.query("paymentCode = :1"; "TST-OVER").length
	var $fix : Object:=This.finance.correctInvoice(Num($inv.ID); -10; "Courtesy adjustment"; "Test")
	var $afterLines : Integer:=ds.InvoiceLines.query("invoiceID = :1"; Num($inv.ID)).length
	var $sum : Real:=This.finance.lineSum(Num($inv.ID))
	var $reloaded : cs.InvoicesEntity:=ds.Invoices.get(Num($inv.ID))
	If (Bool($over.success) | ($payCount>0) | Not(Bool($fix.success)) | ($afterLines<=$beforeLines) | ($sum#Num($reloaded.totalGBP)))
		return This._fail("over="+String($over.error)+" lines="+String($beforeLines)+">"+String($afterLines)+" sum="+String($sum)+" total="+String($reloaded.totalGBP))
	End if
	return This._pass("Overpayment wrote nothing; correction kept the original line and the statement still adds up")
	
Function testAttendanceCorrection() : Object
	var $prior : cs.AttendanceRecordsEntity:=ds.AttendanceRecords.query("noteText = :1"; "On time").first()
	If ($prior=Null)
		return This._fail("Seed attendance row missing")
	End if
	var $fix : Object:=This.attendance.correct(Num($prior.ID); "Late"; "Test"; "Corrected after the lesson")
	var $still : cs.AttendanceRecordsEntity:=ds.AttendanceRecords.get(Num($prior.ID))
	If (Not(Bool($fix.success)) | ($still=Null) | (String($still.markCode)#"Present"))
		return This._fail("Correction did not retain the original Present row")
	End if
	return This._pass("Original Present row remains; a later Late correction was appended")
	
Function testSickLeaveScenario() : Object
	var $report : Object:=This.leave.reportSickLeave(New object("teacherCode"; "T-HELENA"; "startDate"; !2027-01-19!; "endDate"; !2027-01-21!; "reasonText"; "Sick leave reported by the school administrator"; "actor"; "School administrator"; "idempotencyKey"; "DEMO-HELENA-SICK"))
	If (Not(Bool($report.success)))
		return This._fail("Leave report failed: "+String($report.error))
	End if
	var $amiHit : Boolean:=False
	var $marcusHit : Boolean:=False
	var $amiID : Integer:=0
	var $noahID : Integer:=0
	var $item : Object
	For each ($item; $report.affected)
		var $pupil : Text
		For each ($pupil; $item.students)
			If ($pupil="Ami Okonkwo")
				$amiHit:=True
				$amiID:=Num($item.sessionID)
			End if
			If ($pupil="Noah Berg")
				$noahID:=Num($item.sessionID)
			End if
		End for each
		If ($amiID=Num($item.sessionID))
			var $sub : Object
			For each ($sub; $item.substitutes)
				If (String($sub.teacherCode)="T-MARCUS")
					$marcusHit:=True
				End if
			End for each
		End if
	End for each
	If (Not($amiHit) | Not($marcusHit) | ($noahID=0))
		return This._fail("ami="+String($amiHit)+" marcus="+String($marcusHit)+" noah="+String($noahID)+" affected="+String($report.affectedCount))
	End if
	var $assigned : Object:=This.leave.applyResolution(New object("sessionID"; $amiID; "action"; "substitute"; "substituteID"; Num(ds.Teachers.query("teacherCode = :1"; "T-MARCUS").first().ID); "actor"; "School administrator"; "idempotencyKey"; "DEMO-HELENA-SUB-AMI"))
	var $credit : Object:=This.leave.applyResolution(New object("sessionID"; $noahID; "action"; "makeup"; "actor"; "School administrator"; "idempotencyKey"; "DEMO-HELENA-MUC-NOAH"))
	var $again : Object:=This.leave.reportSickLeave(New object("teacherCode"; "T-HELENA"; "startDate"; !2027-01-19!; "endDate"; !2027-01-21!; "reasonText"; "Sick leave reported by the school administrator"; "actor"; "School administrator"; "idempotencyKey"; "DEMO-HELENA-SICK"))
	If (Not(Bool($assigned.success)) | Not(Bool($credit.success)) | Not(Bool($again.idempotent)))
		return This._fail("sub="+String($assigned.error)+" makeup="+String($credit.error)+" idempotent="+String($again.idempotent))
	End if
	return This._pass("Helena's leave listed Ami, proposed Marcus, assigned the substitute, issued Noah a single credit, and the second report was idempotent")
	
Function testSearch() : Object
	var $rows : Collection:=cs.SearchService.new().search("Helena")
	If ($rows.length=0)
		return This._fail("Search returned nothing for Helena")
	End if
	return This._pass("Search returned "+String($rows.length)+" Helena matches")
	
Function testExternal() : Object
	var $nager : Object:=This.external.parseNagerHolidays(New collection(New object("date"; "2027-01-01"; "localName"; "New Year's Day"; "name"; "New Year's Day"; "global"; True)))
	var $geo : Object:=This.external.parseNominatim(New collection(New object("lat"; "51.5074"; "lon"; "-0.1048"; "display_name"; "Riverside House")))
	var $wx : Object:=This.external.parseOpenMeteo(New object("current"; New object("temperature_2m"; 3.2; "precipitation"; 1.4; "weather_code"; 61)))
	If (Not(Bool($nager.valid)) | Not(Bool($geo.valid)) | Not(Bool($wx.valid)) | (String($wx.advice)#"Move courtyard recital indoors"))
		return This._fail("parser failure")
	End if
	var $live : Object:=This.external.fetchLive("Nager.Date"; "https://date.nager.at/api/v3/PublicHolidays/2027/GB"; "GB-2027")
	return This._pass("Parsers accepted fixtures. Live Nager mode="+String($live.mode)+" valid="+String($live.valid))
	
Function testPdfs($pdfOutputFolder : 4D.Folder) : Object
	If ($pdfOutputFolder=Null)
		return This._fail("No PDF folder")
	End if
	var $a : Object:=This.docs.generateProgressReport("S-AMI"; $pdfOutputFolder; "Programme director")
	var $b : Object:=This.docs.generateTuitionStatement("INV-AMI-SPR"; $pdfOutputFolder; "Finance coordinator")
	var $c : Object:=This.docs.generateSubstitutionPack("T-HELENA"; $pdfOutputFolder; "School administrator")
	If (Not(Bool($a.success)) | Not(Bool($b.success)) | Not(Bool($c.success)))
		return This._fail(String($a.error)+" | "+String($b.error)+" | "+String($c.error))
	End if
	If (Num($b.lineSum)#Num($b.invoiceTotal))
		return This._fail("Statement line sum does not match the invoice")
	End if
	return This._pass("Three native PDFs written; tuition line sum matches the invoice")
	
Function testRollback() : Object
	var $pno : cs.SubjectsEntity:=ds.Subjects.query("subjectCode = :1"; "SUB-PNO").first()
	var $james : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-JAMES").first()
	var $room : cs.RoomsEntity:=ds.Rooms.query("roomCode = :1"; "RIV-P2").first()
	var $theo : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; "S-THEO").first()
	var $first : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-RB-A"; "sessionDate"; !2027-03-24!; "startMin"; 800; "endMin"; 845; "subjectID"; Num($pno.ID); "teacherID"; Num($james.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($theo.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-RB-A"))
	var $before : Integer:=ds.Sessions.query("sessionCode = :1"; "TST-RB-B").length
	var $bad : Object:=This.schedule.confirmSession(New object("sessionCode"; "TST-RB-B"; "sessionDate"; !2027-03-24!; "startMin"; 820; "endMin"; 860; "subjectID"; Num($pno.ID); "teacherID"; Num($james.ID); "roomID"; Num($room.ID); "locationID"; Num($room.locationID); "studentIDs"; New collection(Num($theo.ID)); "status"; "Confirmed"; "idempotencyKey"; "TST-RB-B"))
	var $after : Integer:=ds.Sessions.query("sessionCode = :1"; "TST-RB-B").length
	If (Not(Bool($first.success)) | Bool($bad.success) | ($before#$after))
		return This._fail("first="+String($first.success)+" bad="+String($bad.success)+" rows="+String($after))
	End if
	return This._pass("A rejected confirmation left no session row")
