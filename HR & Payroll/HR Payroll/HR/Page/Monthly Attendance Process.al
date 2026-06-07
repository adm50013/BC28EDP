page 33066392 "Monthly Attendance Process"
{
    PageType = Card;
    Caption = 'Monthly Attendance Process';
    ApplicationArea = All;


    layout
    {
        area(content)
        {
            group(General)
            {

                field("From Date"; FromDate) { }
                field("To Date"; ToDate) { }

            }
        }
    }

    actions
    {
        area(processing)
        {
            action(GenerateAttendanceUI)
            {
                Promoted = true;
                PromotedCategory = Process;
                Caption = 'Generate Attendance';
                Image = Insert;

                trigger OnAction()
                var
                    AttendanceEnginCU: Codeunit "Attendance Engine";
                begin
                    AttendanceEnginCU.GenerateAttendance(FromDate, ToDate);

                end;
            }
        }
    }

    var
        FromDate: Date;
        ToDate: Date;


    // procedure GenerateAttendance()
    // var
    //     Employee: Record Employee;
    //     Attendance: Record "Employee Attendance";
    //     Engine: Codeunit "Attendance Engine";
    //     WorkDate: Date;
    // begin
    //     if (FromDate = 0D) or (ToDate = 0D) then
    //         Error('Please select date range');

    //     Employee.SetRange(Status, Employee.Status::Active);

    //     if Employee.FindSet() then
    //         repeat
    //             WorkDate := FromDate;

    //             while WorkDate <= ToDate do begin
    //                 // Delete existing record 
    //                 Attendance.SetRange(Date, FromDate, ToDate);
    //                 Attendance.SetRange(Posted, false);
    //                 Attendance.DeleteAll();
    //                 // 🔹 Step 1: Ensure attendance exists FIRST
    //                 if not Attendance.Get(Employee."No.", WorkDate) then begin
    //                     Attendance.Init();
    //                     Attendance.Validate("Employee No.", Employee."No.");
    //                     Attendance.Validate(Date, WorkDate);
    //                     Attendance.Insert(true);
    //                 end;

    //                 // 🔹 Step 2: Process Punch → update In/Out/Hours
    //                 Engine.ProcessAttendance(Employee."No.", WorkDate);

    //                 // 🔹 Step 3: Re-fetch updated record
    //                 Attendance.Get(Employee."No.", WorkDate);

    //                 // 🔹 Step 4: Apply status
    //                 Engine.GetAttendanceStatus(Attendance);
    //                 Attendance.Modify();

    //                 WorkDate += 1;
    //             end;

    //         until Employee.Next() = 0;

    //     Message('Attendance generated successfully');
    // end;


}