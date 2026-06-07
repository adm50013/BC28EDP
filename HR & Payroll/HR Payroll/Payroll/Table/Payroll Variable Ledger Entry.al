table 33066396 "Payroll Variable Ledger Entry"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }

        field(2; "Salary Cycle Code"; Code[20])
        {
        }

        field(3; "Employee No."; Code[20])
        {
            TableRelation = Employee;
        }

        field(4; "Component Code"; Code[20])
        {
            TableRelation = "Salary Component";
        }

        field(5; Amount; Decimal)
        {
        }

        field(6; "Posting Date"; Date)
        {
        }

        field(7; "Document No."; Code[20])
        {
        }

        field(8; Month; Integer)
        {
        }

        field(9; Year; Integer)
        {
        }

        field(10; Type; Option)
        {
            OptionMembers = Earning,Deduction;
        }

        field(11; Description; Text[100])
        {
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }

        key(Key2; "Employee No.", "Salary Cycle Code")
        {
        }
    }
}