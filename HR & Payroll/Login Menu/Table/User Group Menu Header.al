table 33066391 "User Group Menu Header"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "User Group"; Code[20])
        {
            TableRelation = "Portal User Group";
        }

        field(2; Description; Text[100]) { }
        field(3; "Menu Code"; Code[20])
        {
            TableRelation = "Menu Master"."Menu Code";


        }
        field(10; "Last Modified At"; DateTime)
        {
            Caption = 'Last Modified At';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "User Group")
        {
            Clustered = true;
        }
    }
    // Helper method to refresh the timestamp
    procedure UpdateModificationTime()
    begin
        Rec."Last Modified At" := CurrentDateTime;
        Rec.Modify();
    end;
}