table 33066377 "Shift Master"
{
    Caption = 'Shift Master';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }

        field(2; "Description"; Text[100])
        {
            Caption = 'Description';
        }

        // 🔹 Core Timing
        field(10; "Start Time"; Time)
        {
            Caption = 'Start Time';

            trigger OnValidate()
            begin
                CalculateWorkingHours();
            end;
        }

        field(11; "End Time"; Time)
        {
            Caption = 'End Time';

            trigger OnValidate()
            begin
                CalculateWorkingHours();
            end;
        }

        field(12; "Working Hours"; Decimal)
        {
            Caption = 'Working Hours';
            Editable = false;
        }

        // 🔹 Attendance Rules
        // field(20; "Grace Time (Min)"; Integer)
        // {
        //     Caption = 'Late Entry Grace (Minutes)';
        // }
        field(25; "Late Grace Time (Min)"; Integer) { }
        field(23; "Early Exit Grace Time (Min)"; Integer) { }
        field(21; "Min Half Day Hours"; Decimal)
        {
            Caption = 'Minimum Hours for Half Day';
        }

        field(22; "Min Full Day Hours"; Decimal)
        {
            Caption = 'Minimum Hours for Full Day';
        }

        // 🔹 Special Case
        field(30; "Night Shift"; Boolean)
        {
            Caption = 'Crosses Midnight';
            Editable = false;
        }
        field(31; "Punch Capture Before (Min)"; Integer)
        {
            Caption = 'Punch Capture Before (Min)';
            InitValue = 120;
        }

        field(32; "Punch Capture After (Min)"; Integer)
        {
            Caption = 'Punch Capture After (Min)';
            InitValue = 120;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    trigger OnModify()
    begin
        CalculateWorkingHours();
    end;

    // 🔹 Core Calculation
    procedure CalculateWorkingHours()
    var
        StartDT: DateTime;
        EndDT: DateTime;
        Day: Date;
    begin
        if ("Start Time" = 0T) or ("End Time" = 0T) then begin
            "Working Hours" := 0;
            exit;
        end;

        Day := Today;

        if "End Time" < "Start Time" then begin
            // Night shift
            StartDT := CreateDateTime(Day, "Start Time");
            EndDT := CreateDateTime(Day + 1, "End Time");
            "Night Shift" := true;
        end else begin
            StartDT := CreateDateTime(Day, "Start Time");
            EndDT := CreateDateTime(Day, "End Time");
            "Night Shift" := false;
        end;

        "Working Hours" := Round((EndDT - StartDT) / 3600000, 0.01);
        CalculateAttendanceRules();
    end;

    local procedure CalculateAttendanceRules()
    var
        GraceHours: Decimal;
    begin
        GraceHours := ("Late Grace Time (Min)" + "Early Exit Grace Time (Min)") / 60;

        // Full Day
        "Min Full Day Hours" := Round("Working Hours" - GraceHours, 0.01);

        // Half Day
        "Min Half Day Hours" := Round("Working Hours" / 2, 0.01);
    end;
}