table 33066121 "Material Issue Header"
{
    fields
    {
        field(1; "No."; Code[20]) { }

        field(2; "Indent No."; Code[20])
        {
            TableRelation = "Material Indent Header"."No.";
        }

        field(3; "Issue Date"; Date) { }

        field(4; "Issued To"; Code[20])
        {
            TableRelation = Employee."No.";
        }

        field(5; "Status"; Option)
        {
            OptionMembers = Open,Posted;

        }

        field(6; "Location Code"; Code[10])
        {
            TableRelation = Location.Code;
        }
        field(7; "Department Code"; Code[20])
        {
            TableRelation = "Dimension Value".Code WHERE("Dimension Code" = CONST('DEPARTMENT'));
        }
        field(8; "Remarks"; Text[250]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
    trigger OnInsert()
    var
        NoSeriesManagementCU: Codeunit "No. Series";
        MaterialSetup: Record "Material Setup";
    begin
        if "No." = '' then begin
            MaterialSetup.Get();
            MaterialSetup.TestField("Material Issue Nos.");
            "No." := NoSeriesManagementCU.GetNextNo(MaterialSetup."Material Issue Nos.", WorkDate());
        end;
    end;
}