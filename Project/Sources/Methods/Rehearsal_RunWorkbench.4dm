//%attributes = {"invisible":true}
#DECLARE($initialPage : Integer)
SET MENU BAR(1)
var $win : Integer:=Open form window("MainWorkbench"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE("Rehearsal — Northbank Music Academy"; $win)
var $data : Object:=New object("initialPage"; ($initialPage>=1) ? $initialPage : 1)
DIALOG("MainWorkbench"; $data)
CLOSE WINDOW($win)
