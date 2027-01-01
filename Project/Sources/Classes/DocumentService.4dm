Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function generateProgressReport($studentCode : Text; $outputFolder : 4D.Folder; $issuedBy : Text) : Object
	var $student : cs.StudentsEntity:=ds.Students.query("studentCode = :1"; $studentCode).first()
	If ($student=Null)
		return This.util.fail("Student not found")
	End if
	var $goals : cs.LearningGoalsSelection:=ds.LearningGoals.query("studentID = :1"; Num($student.ID))
	var $notes : cs.ProgressNotesSelection:=ds.ProgressNotes.query("studentID = :1"; Num($student.ID)).orderBy("observedOn desc")
	var $goalText : Text:=""
	var $g : cs.LearningGoalsEntity
	For each ($g; $goals)
		$goalText:=$goalText+String($g.status)+"  |  "+This.util.dateToISO($g.targetDate)+"  |  "+String($g.goalText)+"\r"
	End for each
	If (Length($goalText)=0)
		$goalText:="No learning goals recorded."
	End if
	var $noteText : Text:=""
	var $n : cs.ProgressNotesEntity
	For each ($n; $notes)
		$noteText:=$noteText+This.util.dateToISO($n.observedOn)+"  |  "+String($n.milestoneCode)+"  |  score "+String(Num($n.scoreValue))+"  |  "+String($n.observationText)+"\r"
	End for each
	If (Length($noteText)=0)
		$noteText:="No assessment observations recorded."
	End if
	var $ver : Integer:=ds.IssuedDocuments.query("docKind = :1 AND subjectCode = :2"; "ProgressReport"; $studentCode).length+1
	var $docNum : Text:=This.util.nextCode("DOC-PR"; ds.IssuedDocuments.getCount())+"-V"+String($ver)
	var $data : Object:=New object(\
		"docNumber"; $docNum; \
		"docTitle"; "PROGRESS REPORT"; \
		"issuedAt"; Substring(This.util.nowISO(); 1; 19); \
		"issuedBy"; (Length($issuedBy)>0) ? $issuedBy : "Programme director"; \
		"partyLabel"; "Pupil"; \
		"partyValue"; This.util.personName(String($student.givenName); String($student.familyName))+"  ("+String($student.studentCode)+")"; \
		"metaLabel"; "Level"; \
		"metaValue"; String($student.levelName)+"  |  "+String($student.primaryInstrument); \
		"summaryLine"; "Goals: "+String($goals.length)+"   Observations: "+String($notes.length); \
		"sectionTitle"; "Goals and observations"; \
		"bodyText"; $goalText+"\r"+$noteText; \
		"footerText"; "Northbank Music Academy  |  Progress report  |  Printed styling is independent of the desk theme"\
	)
	return This._finish("PrintProgressReport"; $data; $outputFolder; "northbank-progress-"+$studentCode+".pdf"; "ProgressReport"; $ver; $issuedBy; $studentCode)
	
Function generateTuitionStatement($invoiceNumber : Text; $outputFolder : 4D.Folder; $issuedBy : Text) : Object
	var $inv : cs.InvoicesEntity:=ds.Invoices.query("invoiceNumber = :1"; $invoiceNumber).first()
	If ($inv=Null)
		return This.util.fail("Invoice not found")
	End if
	var $student : cs.StudentsEntity:=ds.Students.get(Num($inv.studentID))
	var $lines : cs.InvoiceLinesSelection:=ds.InvoiceLines.query("invoiceID = :1"; Num($inv.ID))
	var $body : Text:=""
	var $sum : Real:=0
	var $line : cs.InvoiceLinesEntity
	For each ($line; $lines)
		$sum:=$sum+Num($line.lineGBP)
		$body:=$body+String($line.descriptionText)+"    "+String(Num($line.quantity); "##0")+" x "+String(Num($line.unitGBP); "###0.00")+" = "+String(Num($line.lineGBP); "###0.00")+"\r"
	End for each
	var $pays : cs.PaymentsSelection:=ds.Payments.query("invoiceID = :1"; Num($inv.ID))
	var $pay : cs.PaymentsEntity
	For each ($pay; $pays)
		$body:=$body+"Payment "+String($pay.paymentCode)+"  "+This.util.dateToISO($pay.paidOn)+"  "+String(Num($pay.amountGBP); "###0.00")+"  "+String($pay.methodName)+"\r"
	End for each
	$body:=$body+"\rStatement total "+String($sum; "###0.00")+"   Invoice total "+String(Num($inv.totalGBP); "###0.00")+"   Balance "+String(Num($inv.balanceGBP); "###0.00")
	var $ver : Integer:=ds.IssuedDocuments.query("docKind = :1 AND subjectCode = :2"; "TuitionStatement"; $invoiceNumber).length+1
	var $docNum : Text:=This.util.nextCode("DOC-TS"; ds.IssuedDocuments.getCount())+"-V"+String($ver)
	var $data : Object:=New object(\
		"docNumber"; $docNum; \
		"docTitle"; "TUITION STATEMENT"; \
		"issuedAt"; Substring(This.util.nowISO(); 1; 19); \
		"issuedBy"; (Length($issuedBy)>0) ? $issuedBy : "Finance coordinator"; \
		"partyLabel"; "Account"; \
		"partyValue"; This.util.personName(String($student.givenName); String($student.familyName)); \
		"metaLabel"; "Invoice"; \
		"metaValue"; String($inv.invoiceNumber)+"  |  "+String($inv.status)+"  |  due "+This.util.dateToISO($inv.dueDate); \
		"summaryLine"; "Line sum "+String($sum; "###0.00")+" GBP   Balance "+String(Num($inv.balanceGBP); "###0.00")+" GBP"; \
		"sectionTitle"; "Lines, receipts, and balance"; \
		"bodyText"; $body; \
		"footerText"; "Northbank Music Academy  |  Tuition statement  |  Amounts are the issued snapshot"; \
		"lineSum"; $sum\
	)
	var $res : Object:=This._finish("PrintTuitionStatement"; $data; $outputFolder; "northbank-tuition-"+$invoiceNumber+".pdf"; "TuitionStatement"; $ver; $issuedBy; $invoiceNumber)
	$res.lineSum:=$sum
	$res.invoiceTotal:=Num($inv.totalGBP)
	return $res
	
Function generateSubstitutionPack($teacherCode : Text; $outputFolder : 4D.Folder; $issuedBy : Text) : Object
	var $teacher : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; $teacherCode).first()
	If ($teacher=Null)
		return This.util.fail("Teacher not found")
	End if
	var $leave : cs.TeacherLeavesEntity:=ds.TeacherLeaves.query("teacherID = :1 AND leaveKind = :2"; Num($teacher.ID); "Sick").orderBy("ID desc").first()
	var $body : Text:=""
	If ($leave=Null)
		$body:="No sick leave is recorded for "+String($teacher.teacherCode)+". The published timetable is unchanged."
	Else
		var $pack : Object:=cs.LeaveService.new().proposeForLeave(Num($leave.ID))
		$body:="Sick leave "+This.util.dateToISO($leave.startDate)+" to "+This.util.dateToISO($leave.endDate)+"  |  "+String($leave.reasonText)+"\r\r"
		var $item : Object
		For each ($item; $pack.affected)
			$body:=$body+String($item.sessionCode)+"  "+String($item.sessionDate)+"  "+String($item.startText)+"-"+String($item.endText)+"  "+String($item.subjectName)+"\r"
			$body:=$body+"Pupils: "+$item.students.join(", ")+"\r"
			var $sub : Object
			var $subText : Text:="none"
			If (($item.substitutes#Null) & ($item.substitutes.length>0))
				$subText:=""
				For each ($sub; $item.substitutes)
					$subText:=$subText+String($sub.teacherName)+" ("+String($sub.teacherCode)+") "
				End for each
			End if
			$body:=$body+"Substitutes: "+$subText+"\r"
			var $room : Object
			var $roomText : Text:=""
			If ($item.rooms#Null)
				For each ($room; $item.rooms)
					If (Bool($room.sameHouse))
						$roomText:=$roomText+String($room.roomCode)+" "
					End if
				End for each
			End if
			$body:=$body+"Rooms in house: "+$roomText+"\r\r"
		End for each
	End if
	var $ver : Integer:=ds.IssuedDocuments.query("docKind = :1 AND subjectCode = :2"; "SubstitutionPack"; $teacherCode).length+1
	var $docNum : Text:=This.util.nextCode("DOC-SP"; ds.IssuedDocuments.getCount())+"-V"+String($ver)
	var $data : Object:=New object(\
		"docNumber"; $docNum; \
		"docTitle"; "SUBSTITUTION PACK"; \
		"issuedAt"; Substring(This.util.nowISO(); 1; 19); \
		"issuedBy"; (Length($issuedBy)>0) ? $issuedBy : "School administrator"; \
		"partyLabel"; "Teacher"; \
		"partyValue"; This.util.personName(String($teacher.givenName); String($teacher.familyName)); \
		"metaLabel"; "House"; \
		"metaValue"; "Published timetable exception"; \
		"summaryLine"; "Proposals are suggestions. Confirmation still runs the conflict rules."; \
		"sectionTitle"; "Affected sessions"; \
		"bodyText"; $body; \
		"footerText"; "Northbank Music Academy  |  Substitution pack"\
	)
	return This._finish("PrintSubstitutionPack"; $data; $outputFolder; "northbank-substitution-"+$teacherCode+".pdf"; "SubstitutionPack"; $ver; $issuedBy; $teacherCode)
	
Function _finish($formName : Text; $data : Object; $outputFolder : 4D.Folder; $fileName : Text; $kind : Text; $ver : Integer; $issuedBy : Text; $subject : Text) : Object
	var $pdf : 4D.File:=This._printFormToPdf($formName; $data; $outputFolder; $fileName)
	If (($pdf=Null) | (Not($pdf.exists)) | ($pdf.size=0))
		return This.util.fail("Native PDF print produced no output for "+$formName)
	End if
	var $doc : cs.IssuedDocumentsEntity:=ds.IssuedDocuments.new()
	$doc.docNumber:=String($data.docNumber)
	$doc.docKind:=$kind
	$doc.docVersion:=$ver
	$doc.issuedAtISO:=This.util.nowISO()
	$doc.issuedBy:=$issuedBy
	$doc.subjectCode:=$subject
	$doc.pdfFileName:=$fileName
	$doc.snapshotData:=$data
	$doc.save()
	var $res : Object:=This.util.ok()
	$res.file:=$pdf
	$res.docNumber:=String($data.docNumber)
	return $res
	
Function _printFormToPdf($formName : Text; $formData : Object; $outputFolder : 4D.Folder; $fileName : Text) : 4D.File
	If (Not($outputFolder.exists))
		$outputFolder.create()
	End if
	var $pdfFile : 4D.File:=$outputFolder.file($fileName)
	If ($pdfFile.exists)
		$pdfFile.delete()
	End if
	SET PRINT OPTION(Destination option; 3; $pdfFile.platformPath)
	SET PRINT OPTION(Paper option; "A4")
	SET PRINT OPTION(Orientation option; 1)
	OPEN PRINTING JOB
	var $printedHeight : Integer:=Print form($formName; $formData)
	CLOSE PRINTING JOB
	return $pdfFile
