table 33066381 "Employee Attendance"
{
    Caption = 'Employee Attendance';
    DataClassification = CustomerContent;

    fields
    {
        // 🔹 Primary Key
        field(1; "Employee No."; Code[20])
        {
            TableRelation = Employee;
            trigger OnValidate()
            var
                Emp: Record Employee;
            begin
                if "Employee No." = '' then begin
                    "Employee Name" := '';
                    "HR Group Code" := '';
                    exit;
                end;

                if not Emp.Get("Employee No.") then
                    Error('Employee %1 does not exist', "Employee No.");

                "Employee Name" := Emp."First Name" + ' ' + Emp."Last Name";

                Validate("HR Group Code", Emp."HR Group Code");
            end;
        }

        field(2; "Date"; Date) { }

        // 🔹 Info
        field(3; "Employee Name"; Text[100])
        {
            Editable = false;
        }

        field(4; "HR Group Code"; Code[20])
        {
            TableRelation = "HR Group";

            trigger OnValidate()
            var
                // ShiftRec: Record "Shift Master";
                HRgroupRec: Record "HR Group";
            begin
                // 🔹 Get HR Group
                if not HRgroupRec.Get("HR Group Code") then
                    exit;

                // 🔹 Assign Default Shift
                if HRgroupRec."Shift Code" <> '' then begin
                    // Validate("Default Shift", HRgroupRec."Shift Code");
                    "Default Shift" := HRgroupRec."Shift Code";
                end;
            end;
        }
        field(5; "Default Shift"; Code[20])
        {

        }

        field(6; "Shift Code"; Code[20])
        {
            TableRelation = "Shift Master";
            trigger OnValidate()
            var
                ShiftRec: Record "Shift Master";
            begin
                if ShiftRec.Get("Shift Code") then begin
                    "Start Time" := ShiftRec."Start Time";
                    "End Time" := ShiftRec."End Time";
                end;
            end;
        }
        field(7; "Start Time"; Time)
        {

        }
        field(8; "End Time"; Time)
        {

        }
        // 🔹 Time Tracking
        field(9; "In Time"; Time)
        {
            trigger OnValidate()
            begin
                CalculateWorkingHours();
            end;
        }
        field(11; "Out Time"; Time)
        {
            trigger OnValidate()
            begin
                CalculateWorkingHours();
            end;
        }

        field(12; "Working Hours"; Decimal)
        {
            Editable = false;
        }
        field(13; "Early Exit Minutes"; Decimal)
        {

        }
        field(14; "Late Minutes"; Decimal) { }
        field(15; "Overtime Hours"; Decimal) { }
        // 🔹 Result
        field(20; Status; Enum "Attendance Status") { }

        field(21; "Is Holiday"; Boolean) { }
        field(22; "Is Weekly Off"; Boolean) { }
        field(23; "Is Leave"; Boolean) { }

        // 🔹 Optional Flags
        field(30; "Late Entry"; Boolean) { }
        field(31; "Early Exit"; Boolean) { }

        // 🔹 Audit
        field(40; "Created Date Time"; DateTime)
        {
            Editable = false;
        }
        field(45; Posted; Boolean)
        {
            Editable = false;
        }

    }

    keys
    {
        key(PK; "Employee No.", "Date")
        {
            Clustered = true;
        }
    }

    // 🔹 Triggers

    trigger OnInsert()
    begin

        "Created Date Time" := CurrentDateTime;
        AssignShift();
    end;

    // 🔹 Calculation

    procedure AssignShift()
    var
        ShiftAssign: Record "Employee Shift Assignment";
        HRGroup: Record "HR Group";
        Emp: Record Employee;
    begin
        // 🔹 1. Check specific assignment
        ShiftAssign.SetRange("Employee No.", "Employee No.");
        ShiftAssign.SetFilter("From Date", '<=%1', "Date");
        ShiftAssign.SetFilter("To Date", '>=%1|%2', "Date", 0D);
        if ShiftAssign.FindFirst() then begin
            Validate("Shift Code", ShiftAssign."Shift Code");
            exit;
        end;

        // 🔹 2. Fallback to HR Group
        if Emp.Get("Employee No.") then
            if HRGroup.Get(Emp."HR Group Code") then
                Validate("Shift Code", HRGroup."Shift Code");
    end;


    procedure CalculateWorkingHours()
    var
        Shift: Record "Shift Master";
        InDT: DateTime;
        OutDT: DateTime;
        StartDT: DateTime;
        EndDT: DateTime;
        WorkMinutes: Decimal;
        ShiftMinutes: Decimal;
    begin
        // 🔹 Basic validation
        if ("In Time" = 0T) then begin
            "Working Hours" := 0;
            exit;
        end;

        if not Shift.Get("Shift Code") then
            exit;

        // 🔹 Build DateTime
        InDT := CreateDateTime("Date", "In Time");

        if "Out Time" = 0T then begin
            "Working Hours" := 0;
            exit;
        end;

        // 🔥 Handle night shift
        if "Out Time" < "In Time" then
            OutDT := CreateDateTime("Date" + 1, "Out Time")
        else
            OutDT := CreateDateTime("Date", "Out Time");

        // 🔹 Shift Start/End
        StartDT := CreateDateTime("Date", Shift."Start Time");

        if Shift."End Time" < Shift."Start Time" then
            EndDT := CreateDateTime("Date" + 1, Shift."End Time")
        else
            EndDT := CreateDateTime("Date", Shift."End Time");

        // 🔹 Working Hours
        WorkMinutes := (OutDT - InDT) / 60000;
        "Working Hours" := WorkMinutes / 60;

        // 🔹 Shift duration
        ShiftMinutes := (EndDT - StartDT) / 60000;

        // 🔥 Late Entry
        if InDT > StartDT then begin
            "Late Minutes" := (InDT - StartDT) / 60000;

            if "Late Minutes" > Shift."Late Grace Time (Min)" then
                "Late Entry" := true
            else
                "Late Entry" := false;
        end else begin
            "Late Entry" := false;
            "Late Minutes" := 0;
        end;

        // 🔥 Early Exit
        if OutDT < EndDT then begin
            "Early Exit Minutes" := (EndDT - OutDT) / 60000;

            if "Early Exit Minutes" > Shift."Early Exit Grace Time (Min)" then
                "Early Exit" := true
            else
                "Early Exit" := false;
        end else begin
            "Early Exit" := false;
            "Early Exit Minutes" := 0;
        end;

        // 🔥 Overtime
        if WorkMinutes > ShiftMinutes then
            "Overtime Hours" := (WorkMinutes - ShiftMinutes) / 60
        else
            "Overtime Hours" := 0;
    end;

    procedure CalculateLateEarly()
    var
        Shift: Record "Shift Master";
        StartDateTime: DateTime;
        EndDateTime: DateTime;
        InDateTime: DateTime;
        OutDateTime: DateTime;
    begin
        if "Shift Code" = '' then
            exit;

        if not Shift.Get("Shift Code") then
            exit;

        // Build DateTime
        StartDateTime := CreateDateTime("Date", Shift."Start Time");
        EndDateTime := CreateDateTime("Date", Shift."End Time");

        InDateTime := CreateDateTime("Date", "In Time");
        OutDateTime := CreateDateTime("Date", "Out Time");

        // 🔹 Late Entry
        if "In Time" <> 0T then begin
            if InDateTime >
               (StartDateTime + (Shift."Late Grace Time (Min)" * 60000)) then
                "Late Entry" := true
            else
                "Late Entry" := false;
        end;

        // 🔹 Early Exit
        if "Out Time" <> 0T then begin
            if OutDateTime <
               (EndDateTime - (Shift."Early Exit Grace Time (Min)" * 60000)) then
                "Early Exit" := true
            else
                "Early Exit" := false;
        end;
    end;
}