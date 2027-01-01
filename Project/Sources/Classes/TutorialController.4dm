Class constructor
	This.prefsMgr:=cs.PreferencesManager.new()
	This.vm:=cs.WorkbenchViewModel.new()
	This.steps:=This._buildSteps()
	
Function _buildSteps() : Collection
	return New collection(\
		New object("index"; 0; "title"; "The desk"; "targetPage"; 1; "summary"; "Northbank keeps two houses: Riverside House and Hill House. Today is the academy date, 19 January 2027, so the board is not empty."; "actionHint"; "Read today's count, open credits, and the timetable. Nothing here depends on the network."); \
		New object("index"; 1; "title"; "The published term"; "targetPage"; 2; "summary"; "Spring 2027 is already published. Weekly lessons expand around the half-term closure. Helena Voss teaches Ami and Noah on Tuesday and Leila on Thursday."; "actionHint"; "Scan the first fortnight. There is no lesson on 16 February."); \
		New object("index"; 2; "title"; "Helena is ill"; "targetPage"; 3; "summary"; "Report sick leave for Helena Voss from 19 to 21 January. The desk lists the affected pupils and proposes a qualified substitute who is free, plus rooms that still fit."; "actionHint"; "Use Report sick leave. This step is safe to repeat."); \
		New object("index"; 3; "title"; "Cover Ami"; "targetPage"; 3; "summary"; "Marcus Adeyemi is qualified for piano and is not already teaching at Ami's time. Assigning him keeps the lesson and still runs the conflict rules."; "actionHint"; "Select Ami's lesson and choose Assign substitute."); \
		New object("index"; 4; "title"; "Credit Noah"; "targetPage"; 3; "summary"; "If a lesson cannot be covered, policy allows one make-up credit for a teacher cancellation. A no-show does not. The credit can be used once."; "actionHint"; "Select Noah's lesson and choose Issue make-up credit."); \
		New object("index"; 5; "title"; "Attendance stays"; "targetPage"; 6; "summary"; "A correction appends a new row. The original Present mark for Ami is not overwritten."; "actionHint"; "Open Attendance and, if you need to, correct a row."); \
		New object("index"; 6; "title"; "Fees and loans"; "targetPage"; 7; "summary"; "Ami's invoice can be adjusted without deleting the original line. A violin in repair cannot be loaned. Mira already holds violin 14."; "actionHint"; "Open Accounts. The statement total is the sum of the lines."); \
		New object("index"; 7; "title"; "Print the pack"; "targetPage"; 3; "summary"; "The substitution pack is a native PDF. Its colours do not follow the desk theme, and a later print is a new version."; "actionHint"; "Choose Print substitution pack, or export the sample set from the menu.")\
	)
	
Function getStep($index : Integer) : Object
	var $i : Integer:=$index
	If ($i<0)
		$i:=0
	End if
	If ($i>=This.steps.length)
		$i:=This.steps.length-1
	End if
	return This.steps[$i]
	
Function getStepCount() : Integer
	return This.steps.length
	
Function saveProgress($index : Integer)
	var $prefs : Object:=This.prefsMgr.load()
	$prefs.tutorialStep:=$index
	This.prefsMgr.save($prefs)
	
Function applyStep($index : Integer; $actor : Text) : Object
	Case of
		: ($index=2)
			return This.vm.reportHelenaLeave($actor)
		: ($index=3)
			var $ami : cs.SessionsEntity:=ds.Sessions.query("sessionCode = :1"; "SER-AMI-TUE-20270119").first()
			If ($ami=Null)
				return cs.AcademyUtil.new().fail("Ami's lesson was not found")
			End if
			var $marcus : cs.TeachersEntity:=ds.Teachers.query("teacherCode = :1"; "T-MARCUS").first()
			return cs.LeaveService.new().applyResolution(New object("sessionID"; Num($ami.ID); "action"; "substitute"; "substituteID"; Num($marcus.ID); "actor"; $actor; "idempotencyKey"; "TUTORIAL-SUB-AMI"))
		: ($index=4)
			var $noah : cs.SessionsEntity:=ds.Sessions.query("sessionCode = :1"; "SER-NOAH-TUE-20270119").first()
			If ($noah=Null)
				return cs.AcademyUtil.new().fail("Noah's lesson was not found")
			End if
			return cs.LeaveService.new().applyResolution(New object("sessionID"; Num($noah.ID); "action"; "makeup"; "actor"; $actor; "idempotencyKey"; "TUTORIAL-MUC-NOAH"))
		Else
			return cs.AcademyUtil.new().ok()
	End case
