Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function search($queryText : Text) : Collection
	var $rows : Collection:=New collection
	var $q : Text:=$queryText
	If (Length($q)=0)
		return $rows
	End if
	var $like : Text:="@"+$q+"@"
	var $students : cs.StudentsSelection:=ds.Students.query("studentCode = :1 OR givenName = :1 OR familyName = :1"; $like)
	var $s : cs.StudentsEntity
	For each ($s; $students)
		$rows.push(New object("kind"; "Student"; "code"; String($s.studentCode); "label"; This.util.personName(String($s.givenName); String($s.familyName)); "detail"; String($s.levelName)+" "+String($s.primaryInstrument); "id"; Num($s.ID)))
	End for each
	var $teachers : cs.TeachersSelection:=ds.Teachers.query("teacherCode = :1 OR givenName = :1 OR familyName = :1"; $like)
	var $t : cs.TeachersEntity
	For each ($t; $teachers)
		$rows.push(New object("kind"; "Teacher"; "code"; String($t.teacherCode); "label"; This.util.personName(String($t.givenName); String($t.familyName)); "detail"; String($t.employmentKind); "id"; Num($t.ID)))
	End for each
	var $sessions : cs.SessionsSelection:=ds.Sessions.query("sessionCode = :1 OR status = :1 OR resolutionKind = :1"; $like)
	var $ses : cs.SessionsEntity
	For each ($ses; $sessions)
		$rows.push(New object("kind"; "Session"; "code"; String($ses.sessionCode); "label"; This.util.dateToISO($ses.sessionDate)+" "+This.util.minutesToText(Num($ses.startMin)); "detail"; String($ses.status); "id"; Num($ses.ID)))
	End for each
	var $instruments : cs.InstrumentsSelection:=ds.Instruments.query("instrumentCode = :1 OR instrumentName = :1 OR serialNumber = :1 OR status = :1"; $like)
	var $i : cs.InstrumentsEntity
	For each ($i; $instruments)
		$rows.push(New object("kind"; "Instrument"; "code"; String($i.instrumentCode); "label"; String($i.instrumentName); "detail"; String($i.status); "id"; Num($i.ID)))
	End for each
	return $rows
