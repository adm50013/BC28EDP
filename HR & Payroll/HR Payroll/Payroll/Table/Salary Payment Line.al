table 33066398 "Salary Payment Line"
{
    fields
    {
        field(1; "Payment No."; Code[20]) { }

        field(2; "Line No."; Integer) { }

        field(3; "Employee No."; Code[20])
        {
            trigger OnValidate()
            var
                Employee: Record Employee;
            begin
                if Employee.Get("Employee No.") then begin
                    "Bank Account No." := Employee."Bank Account No.";
                    IFSC := Employee."IFSC Code";
                end;

            end;
        }

        field(4; "Employee Name"; Text[150])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Full Name"
                         where("No." = field("Employee No.")));
        }

        field(5; "Bank Account No."; Text[50]) { }

        field(6; IFSC; Code[20]) { }

        field(7; "Net Salary"; Decimal) { }

        field(8; Paid; Boolean) { }
        field(20; "Employee Ledger Entry No."; Integer)
        {
        }
    }

    keys
    {
        key(PK; "Payment No.", "Line No.")
        {
            Clustered = true;
        }
    }
}