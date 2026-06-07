table 33066395 "Payroll Posting Register"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }

        field(2; "Payroll No."; Code[20]) { }

        field(3; "Posting Date"; Date) { }

        field(4; "Posted By"; Code[50]) { }

        field(5; "Posting DateTime"; DateTime) { }

        // 🔷 G/L Entry Tracking
        field(10; "G/L Entry From"; Integer) { }
        field(11; "G/L Entry To"; Integer) { }

        // 🔷 Employee Ledger Tracking
        field(20; "Employee Entry From"; Integer) { }
        field(21; "Employee Entry To"; Integer) { }

        field(30; "Journal Template Name"; Code[20]) { }
        field(31; "Journal Batch Name"; Code[20]) { }

        field(40; "Total Gross Amount"; Decimal) { }
        field(45; "Total Net Amount"; Decimal) { }

        field(50; "No. of Employees"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}