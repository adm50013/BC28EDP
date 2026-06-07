table 33066384 "Leave Application"
{
    Caption = 'Leave Application';
    DataClassification = CustomerContent;
    DrillDownPageId = "Leave Application List";
    LookupPageId = "Leave Application List";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }

        field(2; "Employee No."; Code[20])
        {
            TableRelation = Employee;

            trigger OnValidate()
            var
                Emp: Record Employee;
            begin
                if Emp.Get("Employee No.") then begin
                    "Employee Name" := Emp."First Name" + ' ' + Emp."Last Name";
                    "Leave Group Code" := Emp."Leave Group Code";
                end;
            end;
        }

        field(3; "Employee Name"; Text[100]) { Editable = false; }

        field(4; "Leave Type"; Code[20])
        {
            TableRelation = "Leave Type";
        }

        field(5; "From Date"; Date)
        {
            trigger OnValidate()
            begin
                CalcDays();
            end;

        }
        field(6; "To Date"; Date)
        {
            trigger OnValidate()
            begin
                CalcDays();
            end;
        }

        field(7; "No. of Days"; Decimal) { Editable = false; }

        field(8; "Reason"; Text[100]) { }

        field(9; Status; Enum "Leave Status") { }

        field(10; "Leave Group Code"; Code[20]) { }

        field(11; "Approved By"; Code[50]) { Editable = false; }
        field(12; "Approved Date"; Date) { Editable = false; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Status := Status::Open;
    end;

    procedure CalcDays()
    begin
        if ("From Date" <> 0D) and ("To Date" <> 0D) then
            "No. of Days" := "To Date" - "From Date" + 1;
    end;
}