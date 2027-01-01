Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function issueInvoice($p : Object) : Object
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If (Length($key)>0)
		var $existing : cs.InvoicesEntity:=ds.Invoices.query("idempotencyKey = :1"; $key).first()
		If ($existing#Null)
			var $again : Object:=This.util.ok()
			$again.invoice:=$existing
			$again.idempotent:=True
			return $again
		End if
	End if
	var $student : cs.StudentsEntity:=ds.Students.get(This.util.safeInt($p.studentID))
	var $plan : cs.TuitionPlansEntity:=ds.TuitionPlans.get(This.util.safeInt($p.planID))
	If (($student=Null) | ($plan=Null))
		return This.util.fail("Student and tuition plan are required")
	End if
	var $amount : Real:=Num($plan.amountGBP)
	If ($p.amountGBP#Null)
		$amount:=This.util.safeReal($p.amountGBP)
	End if
	If ($amount<0)
		return This.util.fail("Invoice amount cannot be negative")
	End if
	START TRANSACTION
	var $inv : cs.InvoicesEntity:=ds.Invoices.new()
	$inv.invoiceNumber:=(Length(This.util.safeText($p.invoiceNumber))>0) ? This.util.safeText($p.invoiceNumber) : This.util.nextCode("INV"; ds.Invoices.getCount())
	$inv.studentID:=Num($student.ID)
	$inv.planID:=Num($plan.ID)
	$inv.issueDate:=($p.issueDate#Null) ? $p.issueDate : Current date
	$inv.dueDate:=($p.dueDate#Null) ? $p.dueDate : This.util.addDays($inv.issueDate; 14)
	$inv.status:="Issued"
	$inv.subtotalGBP:=$amount
	$inv.totalGBP:=$amount
	$inv.balanceGBP:=$amount
	$inv.idempotencyKey:=$key
	var $st : Object:=$inv.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save invoice")
	End if
	var $line : cs.InvoiceLinesEntity:=ds.InvoiceLines.new()
	$line.invoiceID:=Num($inv.ID)
	$line.descriptionText:=String($plan.planName)+" tuition"
	$line.quantity:=1
	$line.unitGBP:=$amount
	$line.lineGBP:=$amount
	$st:=$line.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save invoice line")
	End if
	var $led : Object:=This._ledger(Num($inv.ID); 0; Num($student.ID); "Issue"; $amount; "Invoice issued"; This.util.safeText($p.actor); ""; "Issued")
	If (Not(Bool($led.success)))
		CANCEL TRANSACTION
		return $led
	End if
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.invoice:=$inv
	$res.lineTotal:=$amount
	return $res
	
Function recordPayment($p : Object) : Object
	var $key : Text:=This.util.safeText($p.idempotencyKey)
	If (Length($key)>0)
		var $existing : cs.PaymentsEntity:=ds.Payments.query("idempotencyKey = :1"; $key).first()
		If ($existing#Null)
			var $again : Object:=This.util.ok()
			$again.payment:=$existing
			$again.idempotent:=True
			return $again
		End if
	End if
	var $inv : cs.InvoicesEntity:=ds.Invoices.get(This.util.safeInt($p.invoiceID))
	If ($inv=Null)
		return This.util.fail("Invoice not found")
	End if
	var $amount : Real:=This.util.safeReal($p.amountGBP)
	If ($amount<=0)
		return This.util.fail("Payment must be positive")
	End if
	If ($amount>Num($inv.balanceGBP))
		return This.util.fail("Payment exceeds balance")
	End if
	START TRANSACTION
	$inv:=ds.Invoices.get(This.util.safeInt($p.invoiceID))
	If ($amount>Num($inv.balanceGBP))
		CANCEL TRANSACTION
		return This.util.fail("Payment exceeds balance")
	End if
	var $pay : cs.PaymentsEntity:=ds.Payments.new()
	$pay.paymentCode:=(Length(This.util.safeText($p.paymentCode))>0) ? This.util.safeText($p.paymentCode) : This.util.nextCode("PAY"; ds.Payments.getCount())
	$pay.invoiceID:=Num($inv.ID)
	$pay.paidOn:=($p.paidOn#Null) ? $p.paidOn : Current date
	$pay.amountGBP:=$amount
	$pay.methodName:=(Length(This.util.safeText($p.methodName))>0) ? This.util.safeText($p.methodName) : "Bank"
	$pay.referenceText:=This.util.safeText($p.referenceText)
	$pay.idempotencyKey:=$key
	var $st : Object:=$pay.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save payment")
	End if
	var $prior : Text:=String($inv.status)
	$inv.balanceGBP:=Num($inv.balanceGBP)-$amount
	If (Num($inv.balanceGBP)<=0)
		$inv.status:="Paid"
		$inv.balanceGBP:=0
	Else
		$inv.status:="PartPaid"
	End if
	$st:=$inv.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to update invoice balance")
	End if
	var $led : Object:=This._ledger(Num($inv.ID); Num($pay.ID); Num($inv.studentID); "Payment"; $amount; "Payment "+String($pay.paymentCode); This.util.safeText($p.actor); $prior; String($inv.status))
	If (Not(Bool($led.success)))
		CANCEL TRANSACTION
		return $led
	End if
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.payment:=$pay
	$res.invoice:=$inv
	return $res
	
Function correctInvoice($invoiceID : Integer; $deltaGBP : Real; $narrative : Text; $actor : Text) : Object
	var $inv : cs.InvoicesEntity:=ds.Invoices.get($invoiceID)
	If ($inv=Null)
		return This.util.fail("Invoice not found")
	End if
	var $nextBalance : Real:=Num($inv.balanceGBP)+$deltaGBP
	If ($nextBalance<0)
		return This.util.fail("Correction would make the balance negative")
	End if
	START TRANSACTION
	var $priorStatus : Text:=String($inv.status)
	var $priorTotal : Real:=Num($inv.totalGBP)
	$inv.totalGBP:=Num($inv.totalGBP)+$deltaGBP
	$inv.balanceGBP:=$nextBalance
	$inv.subtotalGBP:=Num($inv.subtotalGBP)+$deltaGBP
	If (Num($inv.balanceGBP)=0)
		$inv.status:="Paid"
	Else
		$inv.status:="Adjusted"
	End if
	var $line : cs.InvoiceLinesEntity:=ds.InvoiceLines.new()
	$line.invoiceID:=Num($inv.ID)
	$line.descriptionText:=$narrative
	$line.quantity:=1
	$line.unitGBP:=$deltaGBP
	$line.lineGBP:=$deltaGBP
	var $st : Object:=$line.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save correction line")
	End if
	$st:=$inv.save()
	If (Not(Bool($st.success)))
		CANCEL TRANSACTION
		return This.util.fail("Failed to save corrected invoice")
	End if
	var $led : Object:=This._ledger(Num($inv.ID); 0; Num($inv.studentID); "Correction"; $deltaGBP; $narrative; $actor; $priorStatus; String($inv.status))
	If (Not(Bool($led.success)))
		CANCEL TRANSACTION
		return $led
	End if
	VALIDATE TRANSACTION
	var $res : Object:=This.util.ok()
	$res.invoice:=$inv
	$res.priorTotal:=$priorTotal
	$res.lineCount:=ds.InvoiceLines.query("invoiceID = :1"; $invoiceID).length
	return $res
	
Function lineSum($invoiceID : Integer) : Real
	var $sum : Real:=0
	var $lines : cs.InvoiceLinesSelection:=ds.InvoiceLines.query("invoiceID = :1"; $invoiceID)
	var $line : cs.InvoiceLinesEntity
	For each ($line; $lines)
		$sum:=$sum+Num($line.lineGBP)
	End for each
	return $sum
	
Function _ledger($invoiceID : Integer; $paymentID : Integer; $studentID : Integer; $kind : Text; $amount : Real; $narrative : Text; $actor : Text; $prior : Text; $next : Text) : Object
	var $row : cs.LedgerEntriesEntity:=ds.LedgerEntries.new()
	$row.entryCode:=This.util.nextCode("LED"; ds.LedgerEntries.getCount())
	$row.invoiceID:=$invoiceID
	$row.paymentID:=$paymentID
	$row.studentID:=$studentID
	$row.entryKind:=$kind
	$row.amountGBP:=$amount
	$row.narrative:=$narrative
	$row.actorName:=(Length($actor)>0) ? $actor : "Finance coordinator"
	$row.createdAtISO:=This.util.nowISO()
	$row.priorStatus:=$prior
	$row.newStatus:=$next
	var $st : Object:=$row.save()
	If (Not(Bool($st.success)))
		return This.util.fail("Failed to write ledger entry")
	End if
	var $res : Object:=This.util.ok()
	$res.entry:=$row
	return $res
