table 33066385 "Leave Ledger"
{
    Caption = 'Leave Ledger';
    DataClassification = CustomerContent;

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

                end;
            end;
        }
        field(3; "Employee Name"; Text[100])
        {

        }

        field(4; "Leave Type"; Code[20])
        {
            TableRelation = "Leave Type";
            trigger OnValidate()
            var
                LeaveTypeRec: Record "Leave Type";
            begin
                if LeaveTypeRec.Get("Leave Type") then
                    "Leave Type Description" := LeaveTypeRec.Description;
            end;
        }
        field(5; "Leave Type Description"; Text[100]) { }

        field(6; "Posting Date"; Date) { }

        field(7; "Entry Type"; Enum "Leave Entry Type") { }

        field(8; "No. of Days"; Decimal) { }
        field(9; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(10; "From Date"; Date) { }
        field(11; "To Date"; Date) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}