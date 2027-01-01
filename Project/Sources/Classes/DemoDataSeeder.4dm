Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function ensureSeeded() : Object
	If (ds.Students.getCount()>0)
		var $already : Object:=This.util.ok()
		$already.seeded:=False
		return $already
	End if
	var $err : Text:=This._seed()
	If (Length($err)>0)
		return This.util.fail($err)
	End if
	var $res : Object:=This.util.ok()
	$res.seeded:=True
	$res.students:=ds.Students.getCount()
	$res.sessions:=ds.Sessions.getCount()
	return $res
	
Function resetDemo() : Object
	ds.SessionEquipment.all().drop()
	ds.EquipmentItems.all().drop()
	ds.AuditTrail.all().drop()
	ds.ApiSnapshots.all().drop()
	ds.IssuedDocuments.all().drop()
	ds.Loans.all().drop()
	ds.LedgerEntries.all().drop()
	ds.Payments.all().drop()
	ds.InvoiceLines.all().drop()
	ds.Invoices.all().drop()
	ds.ProgressNotes.all().drop()
	ds.LearningGoals.all().drop()
	ds.MakeupCredits.all().drop()
	ds.AttendanceRecords.all().drop()
	ds.SessionStudents.all().drop()
	ds.Sessions.all().drop()
	ds.Series.all().drop()
	ds.EnsembleMembers.all().drop()
	ds.Ensembles.all().drop()
	ds.Enrolments.all().drop()
	ds.TuitionPlans.all().drop()
	ds.Closures.all().drop()
	ds.Terms.all().drop()
	ds.Rooms.all().drop()
	ds.TeacherLeaves.all().drop()
	ds.AvailabilityWindows.all().drop()
	ds.TeacherSubjects.all().drop()
	ds.Subjects.all().drop()
	ds.Teachers.all().drop()
	ds.StudentGuardians.all().drop()
	ds.Guardians.all().drop()
	ds.Students.all().drop()
	ds.Instruments.all().drop()
	ds.Locations.all().drop()
	ds.Policies.all().drop()
	return This.ensureSeeded()
	
Function _seed() : Text
	var $policy : cs.PoliciesEntity:=ds.Policies.new()
	$policy.policyCode:="POL-STD"
	$policy.noticeHours:=24
	$policy.teacherCancelMakesCredit:=True
	$policy.studentLateCancelMakesCredit:=True
	$policy.noShowMakesCredit:=False
	$policy.creditValidDays:=70
	$policy.isActive:=True
	If (Not(Bool($policy.save().success)))
		return "policy"
	End if
	
	var $riv : Integer:=This._location("LOC-RIV"; "Riverside House"; "18 Blackfriars Road"; "London"; "SE1 8NY"; 51.5074; -0.1048)
	var $hil : Integer:=This._location("LOC-HIL"; "Hill House"; "42 South End Road"; "London"; "NW3 2RA"; 51.556; -0.166)
	If (($riv=0) | ($hil=0))
		return "location"
	End if
	
	var $pno : Integer:=This._subject("SUB-PNO"; "Piano"; "Keyboard"; 45; False)
	var $vln : Integer:=This._subject("SUB-VLN"; "Violin"; "Strings"; 45; False)
	var $cel : Integer:=This._subject("SUB-CEL"; "Cello"; "Strings"; 45; False)
	var $vox : Integer:=This._subject("SUB-VOX"; "Voice"; "Voice"; 30; False)
	var $gui : Integer:=This._subject("SUB-GUI"; "Guitar"; "Guitar"; 30; False)
	var $ens : Integer:=This._subject("SUB-ENS"; "String Ensemble"; "Strings"; 60; True)
	
	var $helena : Integer:=This._teacher("T-HELENA"; "Helena"; "Voss"; $riv; 900; "Faculty")
	var $marcus : Integer:=This._teacher("T-MARCUS"; "Marcus"; "Adeyemi"; $hil; 800; "Faculty")
	var $lin : Integer:=This._teacher("T-LIN"; "Lin"; "Zhao"; $riv; 840; "Faculty")
	var $elena : Integer:=This._teacher("T-ELENA"; "Elena"; "Costa"; $riv; 720; "Faculty")
	var $priya : Integer:=This._teacher("T-PRIYA"; "Priya"; "Shah"; $hil; 600; "Faculty")
	var $owen : Integer:=This._teacher("T-OWEN"; "Owen"; "Blake"; $hil; 600; "Part-time")
	var $james : Integer:=This._teacher("T-JAMES"; "James"; "Okonkwo"; $riv; 480; "Associate")
	var $sofia : Integer:=This._teacher("T-SOFIA"; "Sofia"; "Berg"; $hil; 720; "Faculty")
	This._qual($helena; $pno)
	This._qual($marcus; $pno)
	This._qual($james; $pno)
	This._qual($lin; $vln)
	This._qual($lin; $ens)
	This._qual($sofia; $vln)
	This._qual($sofia; $ens)
	This._qual($elena; $cel)
	This._qual($priya; $vox)
	This._qual($owen; $gui)
	
	var $rP1 : Integer:=This._room("RIV-P1"; "Riverside Piano 1"; $riv; 2; 10; True; False; False)
	var $rP2 : Integer:=This._room("RIV-P2"; "Riverside Piano 2"; $riv; 2; 10; True; True; False)
	var $rEns : Integer:=This._room("RIV-ENS"; "Riverside Ensemble"; $riv; 12; 15; False; True; False)
	This._room("RIV-YARD"; "Riverside Courtyard"; $riv; 30; 20; False; True; True)
	var $hP1 : Integer:=This._room("HIL-P1"; "Hill Piano 1"; $hil; 2; 10; True; True; False)
	This._room("HIL-S1"; "Hill Strings"; $hil; 2; 10; False; False; False)
	This._room("HIL-ENS"; "Hill Ensemble"; $hil; 10; 15; False; True; False)
	This._room("HIL-VOX"; "Hill Voice"; $hil; 4; 5; False; True; False)
	
	var $term : Integer:=This._term()
	This._closure("HALF-2027"; 0; !2027-02-15!; !2027-02-19!; "Spring half term"; "Academy calendar")
	
	var $plan45 : Integer:=This._plan("PLAN-45"; "Weekly 45"; 86; 45)
	var $plan30 : Integer:=This._plan("PLAN-30"; "Weekly 30"; 64; 30)
	var $planEns : Integer:=This._plan("PLAN-ENS"; "Ensemble term"; 120; 60)
	
	var $ami : Integer:=This._student("S-AMI"; "Ami"; "Okonkwo"; $riv; "Grade 5"; "Piano"; False; !2014-04-12!)
	var $noah : Integer:=This._student("S-NOAH"; "Noah"; "Berg"; $riv; "Grade 4"; "Piano"; False; !2015-09-02!)
	var $leila : Integer:=This._student("S-LEILA"; "Leila"; "Shah"; $riv; "Grade 6"; "Piano"; False; !2013-01-20!)
	var $mira : Integer:=This._student("S-MIRA"; "Mira"; "Costa"; $riv; "Grade 3"; "Violin"; False; !2016-06-18!)
	var $felix : Integer:=This._student("S-FELIX"; "Felix"; "Blake"; $riv; "Grade 4"; "Violin"; False; !2014-11-03!)
	var $hana : Integer:=This._student("S-HANA"; "Hana"; "Zhao"; $riv; "Grade 5"; "Cello"; False; !2013-08-09!)
	var $isla : Integer:=This._student("S-ISLA"; "Isla"; "Kerr"; $hil; "Grade 2"; "Piano"; True; !2017-02-14!)
	var $oscar : Integer:=This._student("S-OSCAR"; "Oscar"; "Lind"; $hil; "Grade 7"; "Violin"; False; !2012-05-30!)
	var $eden : Integer:=This._student("S-EDEN"; "Eden"; "Brooks"; $hil; "Grade 3"; "Voice"; False; !2015-12-01!)
	var $callum : Integer:=This._student("S-CALLUM"; "Callum"; "Fraser"; $hil; "Grade 4"; "Guitar"; False; !2014-07-22!)
	var $aisha : Integer:=This._student("S-AISHA"; "Aisha"; "Rahman"; $riv; "Grade 2"; "Violin"; False; !2016-03-11!)
	var $theo : Integer:=This._student("S-THEO"; "Theo"; "Marin"; $riv; "Grade 1"; "Piano"; False; !2018-10-05!)
	If (($ami=0) | ($theo=0))
		return "student"
	End if
	
	This._guardian("G-AMI"; "Ada"; "Okonkwo"; "ada.okonkwo@example.net"; $ami)
	This._guardian("G-NOAH"; "Sigrid"; "Berg"; "sigrid.berg@example.net"; $noah)
	This._guardian("G-LEILA"; "Farah"; "Shah"; "farah.shah@example.net"; $leila)
	This._guardian("G-MIRA"; "Elena"; "Costa"; "family.costa@example.net"; $mira)
	This._guardian("G-ISLA"; "Ruth"; "Kerr"; "ruth.kerr@example.net"; $isla)
	
	This._enrol("ENR-AMI"; $ami; $pno; $helena; $riv; $plan45; "Grade 5")
	This._enrol("ENR-NOAH"; $noah; $pno; $helena; $riv; $plan45; "Grade 4")
	This._enrol("ENR-LEILA"; $leila; $pno; $helena; $riv; $plan45; "Grade 6")
	This._enrol("ENR-MIRA"; $mira; $vln; $lin; $riv; $plan45; "Grade 3")
	This._enrol("ENR-FELIX"; $felix; $vln; $lin; $riv; $plan45; "Grade 4")
	This._enrol("ENR-HANA"; $hana; $cel; $elena; $riv; $plan45; "Grade 5")
	This._enrol("ENR-ISLA"; $isla; $pno; $marcus; $hil; $plan30; "Grade 2")
	This._enrol("ENR-OSCAR"; $oscar; $vln; $sofia; $hil; $plan45; "Grade 7")
	This._enrol("ENR-EDEN"; $eden; $vox; $priya; $hil; $plan30; "Grade 3")
	This._enrol("ENR-CALLUM"; $callum; $gui; $owen; $hil; $plan30; "Grade 4")
	This._enrol("ENR-AISHA"; $aisha; $vln; $lin; $riv; $plan45; "Grade 2")
	This._enrol("ENR-THEO"; $theo; $pno; $james; $riv; $plan30; "Grade 1")
	
	var $ensemble : Integer:=This._ensemble("ENS-RIV-STR"; "Riverside Strings"; $ens; $lin; $riv; $rEns; 8)
	This._member($ensemble; $mira)
	This._member($ensemble; $felix)
	This._member($ensemble; $hana)
	This._member($ensemble; $aisha)
	
	var $tue : Integer:=Day number(!2027-01-12!)
	var $thu : Integer:=Day number(!2027-01-14!)
	var $mon : Integer:=Day number(!2027-01-11!)
	This._series("SER-AMI-TUE"; "Individual"; $pno; $helena; $rP1; $riv; $term; 0; $ami; $tue; 960; 1005)
	This._series("SER-NOAH-TUE"; "Individual"; $pno; $helena; $rP1; $riv; $term; 0; $noah; $tue; 1020; 1065)
	This._series("SER-LEILA-THU"; "Individual"; $pno; $helena; $rP1; $riv; $term; 0; $leila; $thu; 960; 1005)
	This._series("SER-ENS-THU"; "Ensemble"; $ens; $lin; $rEns; $riv; $term; $ensemble; 0; $thu; 1080; 1140)
	This._series("SER-ISLA-MON"; "Individual"; $pno; $marcus; $hP1; $hil; $term; 0; $isla; $mon; 930; 960)
	This._series("SER-THEO-TUE"; "Individual"; $pno; $james; $rP2; $riv; $term; 0; $theo; $tue; 960; 990)
	
	cs.ScheduleService.new().expandAllPublished()
	
	var $goal : cs.LearningGoalsEntity:=ds.LearningGoals.new()
	$goal.studentID:=$ami
	$goal.subjectID:=$pno
	$goal.goalText:="Play the A minor scale hands together at grade tempo, with the cadence in time."
	$goal.targetDate:=!2027-03-20!
	$goal.status:="Active"
	$goal.createdAtISO:=This.util.nowISO()
	$goal.save()
	
	var $first : cs.SessionsEntity:=ds.Sessions.query("sessionCode = :1"; "SER-AMI-TUE-20270112").first()
	If ($first#Null)
		var $note : cs.ProgressNotesEntity:=ds.ProgressNotes.new()
		$note.studentID:=$ami
		$note.teacherID:=$helena
		$note.sessionID:=Num($first.ID)
		$note.goalID:=Num($goal.ID)
		$note.observedOn:=$first.sessionDate
		$note.milestoneCode:="Scale"
		$note.observationText:="Left hand is even. Right hand rushes the turn. Set a slower pulse next week."
		$note.scoreValue:=3
		$note.save()
		var $att : Object:=cs.AttendanceService.new().record(New object("sessionID"; Num($first.ID); "studentID"; $ami; "markCode"; "Present"; "actor"; "Helena Voss"; "noteText"; "On time"))
		If (Not(Bool($att.success)))
			return "attendance "+String($att.error)
		End if
	End if
	
	var $inv : Object:=cs.FinanceService.new().issueInvoice(New object("studentID"; $ami; "planID"; $plan45; "invoiceNumber"; "INV-AMI-SPR"; "issueDate"; !2027-01-06!; "dueDate"; !2027-01-20!; "idempotencyKey"; "SEED-INV-AMI"; "actor"; "Finance coordinator"))
	If (Not(Bool($inv.success)))
		return "invoice "+String($inv.error)
	End if
	cs.FinanceService.new().issueInvoice(New object("studentID"; $noah; "planID"; $plan45; "invoiceNumber"; "INV-NOAH-SPR"; "issueDate"; !2027-01-06!; "dueDate"; !2027-01-13!; "idempotencyKey"; "SEED-INV-NOAH"; "actor"; "Finance coordinator"))
	var $noahInv : cs.InvoicesEntity:=ds.Invoices.query("invoiceNumber = :1"; "INV-NOAH-SPR").first()
	If ($noahInv#Null)
		cs.FinanceService.new().recordPayment(New object("invoiceID"; Num($noahInv.ID); "amountGBP"; 86; "paymentCode"; "PAY-NOAH-1"; "paidOn"; !2027-01-08!; "methodName"; "Bank"; "idempotencyKey"; "SEED-PAY-NOAH"; "actor"; "Finance coordinator"))
	End if
	
	var $vlnLoan : Integer:=This._instrument("VLN-014"; "Academy violin 14"; "Violin"; "NB-VLN-014"; "Good"; "Available"; $riv; 1800)
	var $vlnRepair : Integer:=This._instrument("VLN-015"; "Academy violin 15"; "Violin"; "NB-VLN-015"; "Repair"; "Repair"; $riv; 1600)
	This._instrument("VLN-016"; "Academy violin 16"; "Violin"; "NB-VLN-016"; "Good"; "Available"; $hil; 1700)
	This._instrument("CEL-003"; "Academy cello 3"; "Cello"; "NB-CEL-003"; "Fair"; "Unavailable"; $riv; 3200)
	var $loan : Object:=cs.LoanService.new().issueLoan(New object("instrumentID"; $vlnLoan; "studentID"; $mira; "loanCode"; "LOAN-MIRA-014"; "issuedOn"; !2027-01-08!; "dueOn"; !2027-03-27!; "issueCondition"; "Good"; "idempotencyKey"; "SEED-LOAN-MIRA"; "actor"; "Instrument librarian"))
	If (Not(Bool($loan.success)))
		return "loan "+String($loan.error)
	End if
	If ($vlnRepair=0)
		return "repair instrument"
	End if
	return ""
	
Function _location($code : Text; $name : Text; $address : Text; $city : Text; $postcode : Text; $lat : Real; $lon : Real) : Integer
	var $row : cs.LocationsEntity:=ds.Locations.new()
	$row.locationCode:=$code
	$row.locationName:=$name
	$row.addressLine:=$address
	$row.city:=$city
	$row.postcode:=$postcode
	$row.latitude:=$lat
	$row.longitude:=$lon
	$row.geocodeSource:="Seed"
	$row.geocodedAtISO:=This.util.nowISO()
	$row.isActive:=True
	$row.notes:="Northbank house"
	If (Not(Bool($row.save().success)))
		return 0
	End if
	return Num($row.ID)
	
Function _subject($code : Text; $name : Text; $family : Text; $mins : Integer; $ensemble : Boolean) : Integer
	var $row : cs.SubjectsEntity:=ds.Subjects.new()
	$row.subjectCode:=$code
	$row.subjectName:=$name
	$row.familyName:=$family
	$row.defaultMinutes:=$mins
	$row.isEnsembleSubject:=$ensemble
	$row.save()
	return Num($row.ID)
	
Function _teacher($code : Text; $given : Text; $family : Text; $loc : Integer; $cap : Integer; $kind : Text) : Integer
	var $row : cs.TeachersEntity:=ds.Teachers.new()
	$row.teacherCode:=$code
	$row.givenName:=$given
	$row.familyName:=$family
	$row.email:=Lowercase($given)+"."+Lowercase($family)+"@northbank.example"
	$row.phone:="020 7946 0000"
	$row.homeLocationID:=$loc
	$row.weeklyMinuteCap:=$cap
	$row.isActive:=True
	$row.employmentKind:=$kind
	$row.save()
	return Num($row.ID)
	
Function _qual($teacherID : Integer; $subjectID : Integer)
	var $row : cs.TeacherSubjectsEntity:=ds.TeacherSubjects.new()
	$row.teacherID:=$teacherID
	$row.subjectID:=$subjectID
	$row.qualificationNote:="Academy approved"
	$row.approvedOn:=!2026-09-01!
	$row.save()
	
Function _room($code : Text; $name : Text; $loc : Integer; $cap : Integer; $setup : Integer; $piano : Boolean; $access : Boolean; $outdoor : Boolean) : Integer
	var $row : cs.RoomsEntity:=ds.Rooms.new()
	$row.roomCode:=$code
	$row.roomName:=$name
	$row.locationID:=$loc
	$row.capacity:=$cap
	$row.setupMinutes:=$setup
	$row.hasPiano:=$piano
	$row.isAccessible:=$access
	$row.isOutdoor:=$outdoor
	$row.isActive:=True
	$row.save()
	return Num($row.ID)
	
Function _term() : Integer
	var $row : cs.TermsEntity:=ds.Terms.new()
	$row.termCode:="SPRING-2027"
	$row.termName:="Spring 2027"
	$row.startDate:=!2027-01-11!
	$row.endDate:=!2027-03-26!
	$row.isPublished:=True
	$row.save()
	return Num($row.ID)
	
Function _closure($code : Text; $loc : Integer; $start : Date; $end : Date; $reason : Text; $source : Text)
	var $row : cs.ClosuresEntity:=ds.Closures.new()
	$row.closureCode:=$code
	$row.locationID:=$loc
	$row.startDate:=$start
	$row.endDate:=$end
	$row.reasonText:=$reason
	$row.sourceName:=$source
	$row.save()
	
Function _plan($code : Text; $name : Text; $amount : Real; $mins : Integer) : Integer
	var $row : cs.TuitionPlansEntity:=ds.TuitionPlans.new()
	$row.planCode:=$code
	$row.planName:=$name
	$row.cadence:="Term week"
	$row.amountGBP:=$amount
	$row.minutesPerWeek:=$mins
	$row.isActive:=True
	$row.save()
	return Num($row.ID)
	
Function _student($code : Text; $given : Text; $family : Text; $loc : Integer; $level : Text; $instrument : Text; $access : Boolean; $dob : Date) : Integer
	var $row : cs.StudentsEntity:=ds.Students.new()
	$row.studentCode:=$code
	$row.givenName:=$given
	$row.familyName:=$family
	$row.dateOfBirth:=$dob
	$row.levelName:=$level
	$row.primaryInstrument:=$instrument
	$row.locationID:=$loc
	$row.emergencyName:=$family+" household"
	$row.emergencyPhone:="07700 900000"
	$row.consentPhoto:=($code#"S-THEO")
	$row.consentMedical:=True
	$row.needsAccessible:=$access
	$row.medicalNotes:=$access ? "Step-free studio required" : ""
	$row.isActive:=True
	$row.enrolledOn:=!2026-09-07!
	If (Not(Bool($row.save().success)))
		return 0
	End if
	return Num($row.ID)
	
Function _guardian($code : Text; $given : Text; $family : Text; $email : Text; $studentID : Integer)
	var $g : cs.GuardiansEntity:=ds.Guardians.new()
	$g.guardianCode:=$code
	$g.givenName:=$given
	$g.familyName:=$family
	$g.email:=$email
	$g.phone:="07700 900111"
	$g.relationshipLabel:="Parent"
	$g.save()
	var $link : cs.StudentGuardiansEntity:=ds.StudentGuardians.new()
	$link.studentID:=$studentID
	$link.guardianID:=Num($g.ID)
	$link.isPrimary:=True
	$link.canCollect:=True
	$link.save()
	
Function _enrol($code : Text; $studentID : Integer; $subjectID : Integer; $teacherID : Integer; $loc : Integer; $planID : Integer; $level : Text)
	var $row : cs.EnrolmentsEntity:=ds.Enrolments.new()
	$row.enrolmentCode:=$code
	$row.studentID:=$studentID
	$row.subjectID:=$subjectID
	$row.teacherID:=$teacherID
	$row.locationID:=$loc
	$row.tuitionPlanID:=$planID
	$row.levelName:=$level
	$row.status:="Active"
	$row.startDate:=!2027-01-11!
	$row.endDate:=!2027-03-26!
	$row.weeklyMinutes:=45
	$row.save()
	
Function _ensemble($code : Text; $name : Text; $subjectID : Integer; $directorID : Integer; $loc : Integer; $roomID : Integer; $cap : Integer) : Integer
	var $row : cs.EnsemblesEntity:=ds.Ensembles.new()
	$row.ensembleCode:=$code
	$row.ensembleName:=$name
	$row.subjectID:=$subjectID
	$row.directorID:=$directorID
	$row.locationID:=$loc
	$row.roomID:=$roomID
	$row.capacity:=$cap
	$row.levelName:="Mixed"
	$row.status:="Active"
	$row.save()
	return Num($row.ID)
	
Function _member($ensembleID : Integer; $studentID : Integer)
	var $row : cs.EnsembleMembersEntity:=ds.EnsembleMembers.new()
	$row.ensembleID:=$ensembleID
	$row.studentID:=$studentID
	$row.joinedOn:=!2027-01-11!
	$row.status:="Active"
	$row.save()
	
Function _series($code : Text; $kind : Text; $subjectID : Integer; $teacherID : Integer; $roomID : Integer; $loc : Integer; $termID : Integer; $ensembleID : Integer; $studentID : Integer; $weekday : Integer; $startMin : Integer; $endMin : Integer)
	var $row : cs.SeriesEntity:=ds.Series.new()
	$row.seriesCode:=$code
	$row.seriesKind:=$kind
	$row.subjectID:=$subjectID
	$row.teacherID:=$teacherID
	$row.roomID:=$roomID
	$row.locationID:=$loc
	$row.termID:=$termID
	$row.ensembleID:=$ensembleID
	$row.studentID:=$studentID
	$row.weekdayNum:=$weekday
	$row.startMin:=$startMin
	$row.endMin:=$endMin
	$row.status:="Published"
	$row.publishedAtISO:=This.util.nowISO()
	$row.save()
	
Function _instrument($code : Text; $name : Text; $family : Text; $serial : Text; $condition : Text; $status : Text; $loc : Integer; $value : Real) : Integer
	var $row : cs.InstrumentsEntity:=ds.Instruments.new()
	$row.instrumentCode:=$code
	$row.instrumentName:=$name
	$row.familyName:=$family
	$row.serialNumber:=$serial
	$row.conditionCode:=$condition
	$row.status:=$status
	$row.locationID:=$loc
	$row.replacementValueGBP:=$value
	$row.save()
	return Num($row.ID)
