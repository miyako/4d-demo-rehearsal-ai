Class constructor
	
Function nowISO() : Text
	var $d : Date:=Current date
	var $t : Time:=Current time
	return String($d; ISO date; $t)+"Z"
	
Function dateToISO($d : Date) : Text
	If ($d=!00-00-00!)
		return ""
	End if
	return Substring(String($d; ISO date); 1; 10)
	
Function safeText($v : Variant) : Text
	If ($v=Null)
		return ""
	End if
	return String($v)
	
Function safeInt($v : Variant) : Integer
	If ($v=Null)
		return 0
	End if
	return Int(Num($v))
	
Function safeReal($v : Variant) : Real
	If ($v=Null)
		return 0
	End if
	return Num($v)
	
Function nextCode($prefix : Text; $existingCount : Integer) : Text
	var $seq : Integer:=$existingCount+1
	var $stamp : Text:=Substring(Replace string(String(Current date; ISO date); "-"; ""); 3; 6)
	return $prefix+"-"+$stamp+"-"+String($seq; "0000")
	
Function minutesToText($mins : Integer) : Text
	var $h : Integer:=$mins\60
	var $m : Integer:=$mins%60
	return String($h; "00")+":"+String($m; "00")
	
Function rangesOverlap($a1 : Integer; $a2 : Integer; $b1 : Integer; $b2 : Integer) : Boolean
	return (($a1<$b2) & ($b1<$a2))
	
Function weekdayOf($d : Date) : Integer
	return Day number($d)
	
Function weekStart($d : Date) : Date
	var $n : Integer:=Day number($d)
	var $back : Integer:=0
	If ($n=1)
		$back:=6
	Else
		$back:=$n-2
	End if
	return Add to date($d; 0; 0; -$back)
	
Function addDays($d : Date; $days : Integer) : Date
	return Add to date($d; 0; 0; $days)
	
Function personName($given : Text; $family : Text) : Text
	return $given+" "+$family
	
Function fail($message : Text) : Object
	return New object("success"; False; "error"; $message)
	
Function ok() : Object
	return New object("success"; True; "error"; "")
	
Function audit($area : Text; $code : Text; $action : Text; $actor : Text; $before : Text; $after : Text)
	var $row : cs.AuditTrailEntity:=ds.AuditTrail.new()
	$row.areaName:=$area
	$row.recordCode:=$code
	$row.actionName:=$action
	$row.actorName:=$actor
	$row.beforeText:=$before
	$row.afterText:=$after
	$row.createdAtISO:=This.nowISO()
	$row.save()
	
Function occupyingStatuses() : Collection
	return New collection("Confirmed"; "InProgress"; "Completed")
	
Function isOccupying($status : Text) : Boolean
	return (($status="Confirmed") | ($status="InProgress") | ($status="Completed"))
