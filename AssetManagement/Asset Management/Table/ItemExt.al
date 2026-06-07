tableextension 33066111 ItemExt extends Item
{
    fields
    {
        field(50001; "Is Asset"; Boolean)
        {
            trigger OnValidate()
            var
                MaterialSetup: Record "Material Setup";
            begin
                if MaterialSetup.Get() then begin
                    "FA Class Code" := MaterialSetup."FA Class Code";
                    "FA Subclass Code" := MaterialSetup."FA Subclass Code";
                    "Default Depreciation Book" := MaterialSetup."Default Depreciation Book";
                    "FA Posting Group" := MaterialSetup."FA Posting Group";
                end;
            end;

        }

        field(50002; "FA Class Code"; Code[20]) { TableRelation = "FA Class"; }
        field(50003; "FA Subclass Code"; Code[20]) { TableRelation = "FA Subclass"; }
        field(50004; "Default Depreciation Book"; Code[20]) { TableRelation = "Depreciation Book".Code; }
        field(50005; "FA Posting Group"; Code[20]) { TableRelation = "FA Posting Group"; }

    }

}