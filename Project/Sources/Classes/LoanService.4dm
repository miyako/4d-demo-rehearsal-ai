Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function issueLoan($p : Object) : Object
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If (Length($key)>0)
		var $existing : cs.LoansEntity:=ds.Loans.query("idempotencyKey = :1"; $key).first()
		If ($existing#Null)
			var $again : Object:=This.util.ok()
			$again.loan:=$existing
			$again.idempotent:=True
			return $again
		End if
	End if
	var $instrument : cs.InstrumentsEntity:=ds.Instruments.get(This.util.safeInt($p.instrumentID))
	var $student : cs.StudentsEntity:=ds.Students.get(This.util.safeInt($p.studentID))
	If (($instrument=Null) | ($student=Null))
		return This.util.fail("Instrument and student are required")
	End if
	If (String($instrument.status)#"Available")
		return This.util.fail("Instrument is not available ("+String($instrument.status)+")")
	End if
	START TRANSACTION
	$instrument:=ds.Instruments.get(This.util.safeInt($p.instrumentID))
	If (String($instrument.status)#"Available")
		CANCEL TRANSACTION
		return This.util.fail("Instrument is not available ("+String($instrument.status)+")")
	End if
	var $loan : cs.LoansEntity:=ds.Loans.new()
	$loan.loanCode:=(Length(This.util.safeText($p.loanCode))>0) ? This.util.safeText($p.loanCode) : This.util.nextCode("LOAN"; ds.Loans.getCount())
	$loan.instrumentID:=Num($instrument.ID)
	$loan.studentID:=Num($student.ID)
	$loan.issuedOn:=($p.issuedOn#Null) ? $p.issuedOn : Current date
	$loan.dueOn:=($p.dueOn#Null) ? $p.dueOn : This.util.addDays(Current date; 90)
	$loan.issueCondition:=(Length(This.util.safeText($p.issueCondition))>0) ? This.util.safeText($p.issueCondition) : String($instrument.conditionCode)
	$loan.status:="OnLoan"
	$loan.idempotencyKey:=$key
	var $st : Object:=$loan.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save loan")
	End if
	$instrument.status:="OnLoan"
	$st:=$instrument.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to update instrument status")
	End if
	This.util.audit("Loan"; String($loan.loanCode); "Issue"; This.util.safeText($p.actor); "Available"; "OnLoan")
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.loan:=$loan
	return $res
	
Function returnLoan($loanID : Integer; $condition : Text; $actor : Text) : Object
	var $loan : cs.LoansEntity:=ds.Loans.get($loanID)
	If ($loan=Null)
		return This.util.fail("Loan not found")
	End if
	If (String($loan.status)#"OnLoan")
		return This.util.fail("Loan is not open")
	End if
	START TRANSACTION
	$loan.returnedOn:=Current date
	$loan.returnCondition:=$condition
	$loan.status:="Returned"
	var $st : Object:=$loan.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to close loan")
	End if
	var $instrument : cs.InstrumentsEntity:=ds.Instruments.get(Num($loan.instrumentID))
	$instrument.status:="Available"
	$instrument.conditionCode:=$condition
	$st:=$instrument.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to release instrument")
	End if
	This.util.audit("Loan"; String($loan.loanCode); "Return"; $actor; "OnLoan"; "Returned "+$condition)
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.loan:=$loan
	return $res
