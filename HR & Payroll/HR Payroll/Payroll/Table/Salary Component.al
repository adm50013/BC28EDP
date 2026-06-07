
table 33066369 "Salary Component"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[50]) { }

        // 🔹 Classification
        field(3; Type; Option)
        {
            OptionMembers = Earning,Deduction,EmployerContribution;
        }

        // 🔹 Calculation
        field(4; "Calculation Type"; Option)
        {
            OptionMembers = Fixed,Percentage;
        }

        field(5; "Default Value"; Decimal) { Editable = false; }

        // 🔹 Statutory mapping (PF / ESI)
        field(6; "Statutory Type"; Enum "Statutory Type") { }

        field(7; "Contribution Type"; Enum "Contribution Type") { }

        // 🔹 Posting
        field(10; "Expense G/L"; Code[20])
        {
            TableRelation = "G/L Account"."No."
        where("Income/Balance" = const("Income Statement"));
        }

        field(11; "Payable G/L"; Code[20])
        {
            TableRelation = "G/L Account"."No."
        where("Income/Balance" = const("Balance Sheet"));
        }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}