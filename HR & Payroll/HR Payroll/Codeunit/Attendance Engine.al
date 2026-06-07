codeunit 33066360 "Attendance Engine"
{
    procedure GetAttendanceStatus(var Attendance: Record "Employee Attendance")
    begin
        // Reset flags
        Attendance."Is Holiday" := false;
        Attendance."Is Weekly Off" := false;
        Attendance."Is Leave" := false;

        // 1️⃣ Holiday Check
        if IsHoliday(Attendance."Employee No.", Attendance."Date") then begin
            Attendance."Is Holiday" := true;
            Attendance.Status := Attendance.Status::Holiday;
            exit;
        end;

        // 2️⃣ Weekly Off Check
        if IsWeeklyOff(Attendance."Employee No.", Attendance."Date") then begin
            Attendance."Is Weekly Off" := true;
            Attendance.Status := Attendance.Status::WeeklyOff;
            exit;
        end;

        // 3️⃣ Leave Check
        if IsOnLeave(Attendance."Employee No.", Attendance."Date") then begin
            Attendance."Is Leave" := true;
            Attendance.Status := Attendance.Status::Leave;
            exit;
        end;

        // 4️⃣ Presence
        Attendance.Status := CheckPresence(Attendance."Employee No.", Attendance."Date");
    end;

    local procedure IsHoliday(EmployeeNo: Code[20]; WorkDate: Date): Boolean
    var
        Holiday: Record "Holiday Master";
        Applicability: Record "Holiday Applicability";
        Employee: Record Employee;
    begin
        if not Employee.Get(EmployeeNo) then
            exit(false);

        Holiday.SetRange("From Date", 0D, WorkDate);
        Holiday.SetRange("To Date", WorkDate, DMY2Date(31, 12, 9999));

        if Holiday.FindSet() then
            repeat
                if CheckHolidayApplicability(Holiday."Code", Employee) then
                    exit(true);
            until Holiday.Next() = 0;

        exit(false);
    end;

    local procedure CheckHolidayApplicability(HolidayCode: Code[20]; Employee: Record Employee): Boolean
    var
        Applicability: Record "Holiday Applicability";
    begin
        Applicability.SetRange("Holiday Code", HolidayCode);

        if Applicability.FindSet() then
            repeat
                case Applicability."Applies To" of

                    Applicability."Applies To"::All:
                        exit(true);

                    Applicability."Applies To"::Employee:
                        if Applicability."Reference Code" = Employee."No." then
                            exit(true);

                    Applicability."Applies To"::HRGroup:
                        if Applicability."Reference Code" = Employee."HR Group Code" then
                            exit(true);

                    Applicability."Applies To"::Department:
                        if Applicability."Reference Code" = Employee."Global Dimension 1 Code" then
                            exit(true);

                // Applicability."Applies To"::Designation:
                //     if Applicability."Reference Code" = Employee."Job Title" then
                //         exit(true);
                end;
            until Applicability.Next() = 0;

        exit(false);
    end;


    local procedure IsWeeklyOff(EmployeeNo: Code[20]; WorkDate: Date): Boolean
    var
        WeeklyOff: Record "Weekly Off";
        Employee: Record Employee;
        DayNo: Integer;
        WeekNo: Integer;
        Match: Boolean;
    begin
        if not Employee.Get(EmployeeNo) then
            exit(false);

        // 🔹 Day fix
        DayNo := Date2DWY(WorkDate, 1);
        if DayNo = 7 then
            DayNo := 0;

        // 🔹 Week of month
        WeekNo := (Date2DMY(WorkDate, 1) - 1) DIV 7 + 1;

        WeeklyOff.SetRange("Day", DayNo);

        if WeeklyOff.FindSet() then
            repeat
                Match := false;

                case WeeklyOff."Week Type" of
                    WeeklyOff."Week Type"::All:
                        Match := true;

                    WeeklyOff."Week Type"::First:
                        Match := WeekNo = 1;

                    WeeklyOff."Week Type"::Second:
                        Match := WeekNo = 2;

                    WeeklyOff."Week Type"::Third:
                        Match := WeekNo = 3;

                    WeeklyOff."Week Type"::Fourth:
                        Match := WeekNo = 4;
                end;

                if Match then
                    if CheckWeeklyOffApplicability(WeeklyOff."Code", Employee) then
                        exit(true);

            until WeeklyOff.Next() = 0;

        exit(false);
    end;

    local procedure CheckWeeklyOffApplicability(WeeklyOffCode: Code[20]; Employee: Record Employee): Boolean
    var
        Applicability: Record "Weekly Off Applicability";
    begin
        Applicability.SetRange("Weekly Off Code", WeeklyOffCode);

        if Applicability.FindSet() then
            repeat
                case Applicability."Applies To" of

                    Applicability."Applies To"::All:
                        exit(true);

                    Applicability."Applies To"::Employee:
                        if Applicability."Reference Code" = Employee."No." then
                            exit(true);

                    Applicability."Applies To"::HRGroup:
                        if Applicability."Reference Code" = Employee."HR Group Code" then
                            exit(true);

                    Applicability."Applies To"::Department:
                        if Applicability."Reference Code" = Employee."Global Dimension 1 Code" then
                            exit(true);

                // Applicability."Applies To"::Designation:
                //     if Applicability."Reference Code" = Employee."Job Title" then
                //         exit(true);
                end;
            until Applicability.Next() = 0;

        exit(false);
    end;


    local procedure IsOnLeave(EmployeeNo: Code[20]; WorkDate: Date): Boolean
    var
        LeaveApp: Record "Leave Application";
    begin
        LeaveApp.SetRange("Employee No.", EmployeeNo);
        LeaveApp.SetRange(Status, LeaveApp.Status::Approved);

        LeaveApp.SetFilter("From Date", '<=%1', WorkDate);
        LeaveApp.SetFilter("To Date", '>=%1', WorkDate);

        exit(LeaveApp.FindFirst());
    end;

    local procedure CheckPresence(EmployeeNo: Code[20]; WorkDate: Date): Enum "Attendance Status"
    var
        Attendance: Record "Employee Attendance"; // your table
        Shift: Record "Shift Master";
        ShiftCode: Code[20];
    begin
        // If no attendance → Absent
        if not Attendance.Get(EmployeeNo, WorkDate) then
            exit("Attendance Status"::Absent);
        // GetShift
        Shift.Get(Attendance."Shift Code");
        // Basic logic (can expand later)
        if Attendance."Working Hours" >= Shift."Min Full Day Hours" then
            exit("Attendance Status"::Present);

        if Attendance."Working Hours" >= Shift."Min Half Day Hours" then
            exit("Attendance Status"::HalfDay);

        exit("Attendance Status"::Absent);
    end;

    local procedure GetShift(EmployeeNo: Code[20]; WorkDate: Date): Code[20]
    var
        ShiftAssign: Record "Employee Shift Assignment";
        Employee: Record Employee;
    begin
        // 1️⃣ Check specific assignment
        ShiftAssign.SetRange("Employee No.", EmployeeNo);
        ShiftAssign.SetRange("From Date", 0D, WorkDate);
        ShiftAssign.SetRange("To Date", WorkDate, DMY2Date(31, 12, 9999));

        if ShiftAssign.FindFirst() then
            exit(ShiftAssign."Shift Code");

        // 2️⃣ Fallback → HR Group
        if Employee.Get(EmployeeNo) then
            exit(GetDefaultShift(Employee."HR Group Code"));

        exit('');
    end;

    local procedure GetDefaultShift(HRGroupCode: Code[20]): Code[20]
    var
        HRGroup: Record "HR Group";
    begin
        if HRGroup.Get(HRGroupCode) then
            exit(HRGroup."Shift Code");

        exit('');
    end;

    procedure ProcessAttendance(EmployeeNo: Code[20]; WorkDate: Date)
    var
        Punch: Record "Employee Punch";
        Attendance: Record "Employee Attendance";
        Shift: Record "Shift Master";
        FirstIn: DateTime;
        LastOut: DateTime;
        StartDT: DateTime;
        EndDT: DateTime;
    begin
        // 🔹 Get Attendance (to know shift)
        if not Attendance.Get(EmployeeNo, WorkDate) then
            exit;

        if not Shift.Get(Attendance."Shift Code") then
            exit;

        // 🔹 Build shift window
        StartDT := CreateDateTime(WorkDate, Shift."Start Time");

        // 🔥 Handle night shift
        if Shift."End Time" < Shift."Start Time" then
            EndDT := CreateDateTime(WorkDate + 1, Shift."End Time")
        else
            EndDT := CreateDateTime(WorkDate, Shift."End Time");

        // 🔹 Add buffer (optional but recommended)
        // StartDT := StartDT - (2 * 60 * 60000); // 2 hours before
        // EndDT := EndDT + (2 * 60 * 60000);     // 2 hours after
        StartDT := StartDT - Round(Shift."Punch Capture Before (Min)" * 60000, 1);
        EndDT := EndDT + Round(Shift."Punch Capture After (Min)" * 60000, 1);

        // 🔹 Filter punches inside shift window
        Punch.SetRange("Employee No.", EmployeeNo);
        Punch.SetFilter("Punch DateTime", '%1..%2', StartDT, EndDT);

        if not Punch.FindSet() then
            exit;

        FirstIn := 0DT;
        LastOut := 0DT;

        repeat
            // 🔹 First valid punch → IN
            if (FirstIn = 0DT) or (Punch."Punch DateTime" < FirstIn) then
                FirstIn := Punch."Punch DateTime";

            // 🔹 Last valid punch → OUT
            if (LastOut = 0DT) or (Punch."Punch DateTime" > LastOut) then
                LastOut := Punch."Punch DateTime";

        until Punch.Next() = 0;

        // 🔹 Assign to attendance
        Attendance."In Time" := DT2Time(FirstIn);

        if FirstIn <> LastOut then
            Attendance."Out Time" := DT2Time(LastOut)
        else
            Attendance."Out Time" := 0T;

        Attendance.CalculateWorkingHours();
        Attendance.Modify();
    end;

    procedure GenerateAttendance(FromDate: Date; ToDate: Date)
    var
        Employee: Record Employee;
        Attendance: Record "Employee Attendance";
        AttendanceIsPosted: Record "Employee Attendance";
        Engine: Codeunit "Attendance Engine";
        WorkDate: Date;
    begin
        if (FromDate = 0D) or (ToDate = 0D) then
            Error('Please select date range');
        // .... This will check attendance is posted or not
        AttendanceIsPosted.Reset();
        AttendanceIsPosted.SetRange(Date, FromDate, ToDate);
        AttendanceIsPosted.SetRange("Posted", true);

        if AttendanceIsPosted.FindFirst() then
            Error('Attendance from %1 to %2 has already been used in payroll posting . You must cancel/reverse the payroll before regenerating attendance.', FromDate, ToDate);


        Employee.SetRange(Status, Employee.Status::Active);

        if Employee.FindSet() then
            repeat
                WorkDate := FromDate;

                while WorkDate <= ToDate do begin

                    // 🔹 Step 1: Ensure attendance exists FIRST
                    if not Attendance.Get(Employee."No.", WorkDate) then begin
                        Attendance.Init();
                        Attendance.Validate("Employee No.", Employee."No.");
                        Attendance.Validate(Date, WorkDate);
                        Attendance.Insert(true);
                    end;

                    // 🔹 Step 2: Process Punch → update In/Out/Hours
                    Engine.ProcessAttendance(Employee."No.", WorkDate);

                    // 🔹 Step 3: Re-fetch updated record
                    Attendance.Get(Employee."No.", WorkDate);

                    // 🔹 Step 4: Apply status
                    Engine.GetAttendanceStatus(Attendance);
                    Attendance.Modify();

                    WorkDate += 1;
                end;

            until Employee.Next() = 0;

        Message('Attendance generated successfully');
    end;



}