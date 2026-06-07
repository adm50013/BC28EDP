table 33066392 "User Group Menu Line"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "User Group"; Code[20])
        {
            TableRelation = "User Group Menu Header"."User Group";
        }

        field(2; "Menu Code"; Code[20])
        {
            TableRelation = "Menu Master"."Menu Code";

            trigger OnValidate()
            begin
                InsertChildMenus("User Group", "Menu Code");
            end;
        }

        field(3; Selected; Boolean) { }

        field(4; "Hierarchy Level"; Integer)
        {
            Editable = false;
        }

        field(10; "Display Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Menu Master"."Display Name"
                where("Menu Code" = field("Menu Code")));
        }

        field(11; URL; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Menu Master".URL
                where("Menu Code" = field("Menu Code")));
        }

        field(12; Icon; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Menu Master".Icon
                where("Menu Code" = field("Menu Code")));
        }
    }

    keys
    {
        key(PK; "User Group", "Menu Code")
        {
            Clustered = true;
        }
    }
    fieldgroups
    {
        fieldgroup(DropDown; "Menu Code", "Display Name") { }
        fieldgroup(Brick; "Menu Code", "Display Name") { }
    }
    procedure InsertChildMenus(UserGroup: Code[20]; ParentMenu: Code[20])
    var
        MenuRec: Record "Menu Master";
        UserGMenuLine: Record "User Group Menu Line";
    begin
        MenuRec.Reset();
        MenuRec.SetRange("Parent Menu Code", ParentMenu);

        if MenuRec.FindSet() then
            repeat
                // Insert child if not exists
                if not UserGMenuLine.Get(UserGroup, MenuRec."Menu Code") then begin
                    UserGMenuLine.Init();
                    UserGMenuLine."User Group" := UserGroup;
                    UserGMenuLine."Menu Code" := MenuRec."Menu Code";
                    UserGMenuLine.Selected := true;
                    UserGMenuLine."Hierarchy Level" := MenuRec."Hierarchy Level";
                    UserGMenuLine.Insert();
                end;

                // 🔁 Recursive call for next level
                InsertChildMenus(UserGroup, MenuRec."Menu Code");

            until MenuRec.Next() = 0;
    end;

    trigger OnModify()

    begin
        UpdateHeader();
    end;

    trigger OnDelete()
    begin
        UpdateHeader();
    end;

    trigger OnInsert()
    begin
        UpdateHeader();
    end;


    local procedure UpdateHeader()
    var
        Header: Record "User Group Menu Header";
    begin
        if Header.Get(Rec."User Group") then
            Header.UpdateModificationTime();
    end;
}