table 33066111 "Asset Assignment"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }

        field(2; "FA No."; Code[20])
        {
            TableRelation = "Fixed Asset"."No.";
        }

        field(3; "FA Description"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Fixed Asset".Description WHERE("No." = FIELD("FA No.")));
        }

        field(4; "Employee No."; Code[20])
        {
            TableRelation = Employee."No.";
        }

        field(5; "Employee Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."First Name" WHERE("No." = FIELD("Employee No.")));
        }

        field(6; "Assigned Date"; Date) { }

        field(7; "Returned Date"; Date) { }

        field(8; "Status"; Option)
        {
            OptionMembers = Assigned,Returned,Transferred;
        }

        field(9; "Indent No."; Code[20])
        {
            trigger OnValidate()
            var
                MaterialIssueHeader: Record "Material Issue Header";
            begin
                MaterialIssueHeader.Reset();
                MaterialIssueHeader.SetRange("Indent No.", Rec."Indent No.");
                if not MaterialIssueHeader.FindFirst() then
                    Error('No Issue found for Indent %1', Rec."Indent No.");

                "Issue No" := MaterialIssueHeader."No.";
                MaterialIssueHeader.Modify();
            end;
        }

        field(10; "Document No."; Code[20]) { }

        field(11; "Remarks"; Text[250]) { }
        field(12; Department; code[20]) { }
        field(13; "Item No"; Code[20]) { }
        field(20; "Deployment Status"; Option)
        {
            OptionMembers = Pending,Deployed;
        }
        field(21; "Issue No"; Code[20])
        {

        }
        field(22; "Deploy Entry No."; Integer)
        {

        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }

        key(FANo; "FA No.") { Unique = true; }
        key(Employee; "Employee No.") { }
    }


}