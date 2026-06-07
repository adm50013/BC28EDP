table 33066361 "HRPayroll Setup"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }

        field(10; "Journal Template Name"; Code[20])
        {
            TableRelation = "Gen. Journal Template".Name;
        }

        field(11; "Journal Batch Name"; Code[20])
        {
            TableRelation = "Gen. Journal Batch".Name WHERE("Journal Template Name" = FIELD("Journal Template Name"));
        }

        field(12; "Source Code"; Code[20])
        {
            TableRelation = "Source Code";
        }

        field(13; "Salary Payable Account"; Code[20])
        {
            TableRelation = "G/L Account";
        }
        field(14; "Salary Expense Account"; Code[20])
        {
            TableRelation = "G/L Account";
        }
        // field(15; "Payroll Posting Type"; Option)
        // {
        //     OptionMembers = Summary,Component;
        //     Caption = 'Payroll Posting Type';
        // }
        field(20; "Payroll No. Series"; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(21; "Att No Series"; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(22; "Statutory Payment No Series"; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(23; "Salary Payment No. Series"; Code[20])
        {
            TableRelation = "No. Series";
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}