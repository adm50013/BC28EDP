table 33066386 "Statutory Ledger Entry"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }

        field(2; "Employee No."; Code[20]) { }
        field(3; "Payroll No."; Code[20]) { }

        field(4; "Posting Date"; Date) { }

        field(5; "Component Code"; Code[20]) { } // PF / ESI

        field(6; "Contribution Type"; Option)
        {
            OptionMembers = Employee,Employer;
        }

        field(7; Amount; Decimal) { }

        field(8; "Paid"; Boolean) { }
        field(9; "Payment Date"; Date) { }
    }
}