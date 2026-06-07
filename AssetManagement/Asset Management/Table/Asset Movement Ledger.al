table 33066114 "Asset Movement Ledger"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }

        field(2; "FA No."; Code[20]) { }
        field(3; "Item No."; Code[20]) { }
        field(4; "Description"; Text[100])
        {

            FieldClass = FlowField;
            CalcFormula = lookup("Fixed Asset".Description WHERE("No." = FIELD("FA No.")));
        }
        field(5; "Department"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Asset Assignment".Department where("FA No." = field("FA No.")));
        }

        field(10; "From Building"; Code[20]) { }
        field(11; "From Floor"; Enum "Floor No.") { }
        field(12; "From Room"; Code[20]) { }

        field(20; "To Building"; Code[20]) { }
        field(21; "To Floor"; Enum "Floor No.") { }
        field(22; "To Room"; Code[20]) { }

        field(30; "From Employee"; Code[20]) { }
        field(31; "To Employee"; Code[20]) { }
        field(32; "From Emp Name"; Text[250])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Search Name" where("No." = field("From Employee")));
        }
        field(33; "To Emp Name"; Text[250])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Search Name" where("No." = field("To Employee")));
        }

        field(40; "Movement Type"; Option)
        {
            OptionMembers = Deployment,Transfer,Return;
        }

        field(50; "Posting Date"; DateTime) { }
        field(51; "Document No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}