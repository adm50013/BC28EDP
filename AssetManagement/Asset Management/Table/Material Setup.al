table 33066123 "Material Setup"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }

        field(10; "Material Indent Nos."; Code[20])
        {
            TableRelation = "No. Series";
        }

        field(20; "Material Issue Nos."; Code[20])
        {
            TableRelation = "No. Series";
        }

        field(30; "Purchase Indent Nos."; Code[20])
        {
            TableRelation = "No. Series";
        }
        field(40; "Item Journal Template"; Code[20])
        {
            TableRelation = "Item Journal Template";
        }
        field(42; "Item Journal Batch"; Code[20])
        {
            TableRelation = "Item Journal Batch".Name where("Journal Template Name" = field("Item Journal Template"));
        }
        field(43; "Gen Journal Template"; Code[20])
        {
            TableRelation = "Gen. Journal Template";
        }
        field(44; "Gen Journal Batch"; Code[20])
        {
            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = field("Gen Journal Template"));
        }
        field(50; "FA Journal Template"; Code[20])
        {
            TableRelation = "FA Journal Template";
        }

        field(60; "FA Journal Batch"; Code[20])
        {
            TableRelation = "FA Journal Batch".Name WHERE("Journal Template Name" = FIELD("FA Journal Template"));
        }
        field(63; "Gen. Bus. Posting Group"; Code[20])
        {
            Caption = 'Gen. Bus. Posting Group';
            TableRelation = "Gen. Business Posting Group";
        }
        field(65; "FA Clearing Account"; Code[20])
        {
            TableRelation = "G/L Account"."No.";
        }

        field(70; "FA Class Code"; Code[20]) { TableRelation = "FA Class"; }
        field(80; "FA Subclass Code"; Code[20]) { TableRelation = "FA Subclass"; }
        field(90; "Default Depreciation Book"; Code[20]) { TableRelation = "Depreciation Book".Code; }
        field(100; "FA Posting Group"; Code[20]) { TableRelation = "FA Posting Group"; }
        field(50010; "M-Indent Approval Required"; Boolean)
        {
            Caption = 'M-Indent Approval Required';
        }
        field(50011; "P-Indent Approval Required"; Boolean)
        {
            Caption = 'P-Indent Approval Required';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}