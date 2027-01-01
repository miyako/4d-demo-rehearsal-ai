//%attributes = {"invisible":true}
#DECLARE($formName : Text) : Object
cs.DemoDataSeeder.new().ensureSeeded()
cs.LeaveService.new().reportSickLeave(New object("teacherCode"; "T-HELENA"; "startDate"; !2027-01-19!; "endDate"; !2027-01-21!; "reasonText"; "Sick leave. Cover or credit the published lessons."; "actor"; "School administrator"; "idempotencyKey"; "DEMO-HELENA-SICK"))
return New object("searchQuery"; "Helena")
