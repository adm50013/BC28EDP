table 33066390 "Menu Master"
{
    Caption = 'Menu Master';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Menu Code"; Code[20])
        {
            Caption = 'Menu Code';
            NotBlank = true;
            trigger OnValidate()
            begin
                AssignDisplayOrder();
            end;
        }

        field(2; "Display Name"; Text[100])
        {
            Caption = 'Display Name';
        }

        field(3; "Parent Menu Code"; Code[20])
        {
            Caption = 'Parent Menu Code';
            TableRelation = "Menu Master"."Menu Code";

            trigger OnValidate()
            var
                ParentRec: Record "Menu Master";
            begin
                if "Parent Menu Code" = '' then begin
                    "Hierarchy Level" := 0;
                    exit;
                end;

                if not ParentRec.Get("Parent Menu Code") then
                    Error('Parent menu does not exist.');

                "Hierarchy Level" := ParentRec."Hierarchy Level" + 1;

                AssignDisplayOrder();
                GenerateMenuCode();
            end;
        }

        field(4; "Hierarchy Level"; Integer)
        {
            Editable = false;
        }

        field(5; "Display Order"; Integer)
        {
            Editable = false;
        }

        field(6; URL; Text[50])
        {
            Caption = 'Page URL';
        }

        field(7; Icon; Text[50])
        {
            Caption = 'Icon';
        }

        field(8; "Is Visible"; Boolean)
        {
            InitValue = true;
        }
    }

    keys
    {
        key(PK; "Menu Code")
        {
            Clustered = true;
        }

        key(DisplayOrder; "Display Order") { }
    }
    fieldgroups
    {
        fieldgroup(DropDown; "Menu Code", "Display Name") { }
        fieldgroup(Brick; "Menu Code", "Display Name") { }
    }
    trigger OnDelete()
    var
        ChildRec: Record "Menu Master";
    begin
        ChildRec.SetRange("Parent Menu Code", "Menu Code");

        if ChildRec.FindFirst() then
            Error('You cannot delete menu %1 because it has child menus.', "Menu Code");
    end;

    local procedure AssignDisplayOrder()
    var
        MenuRec: Record "Menu Master";
        ParentRec: Record "Menu Master";
        ParentOrder: Integer;
        NextSegment: Integer;
        StepValue: Integer;
    begin

        // ROOT MENU
        if "Parent Menu Code" = '' then begin
            MenuRec.SetRange("Parent Menu Code", '');
            MenuRec.SetCurrentKey("Display Order");

            if MenuRec.FindLast() then
                "Display Order" := MenuRec."Display Order" + 1000
            else
                "Display Order" := 1000;

            exit;
        end;

        if not ParentRec.Get("Parent Menu Code") then
            Error('Parent menu not found.');

        ParentOrder := ParentRec."Display Order";

        case "Hierarchy Level" of
            1:
                StepValue := 100;
            2:
                StepValue := 10;
            3:
                StepValue := 1;
        end;

        MenuRec.Reset();
        MenuRec.SetRange("Parent Menu Code", "Parent Menu Code");
        MenuRec.SetCurrentKey("Display Order");

        if MenuRec.FindLast() then
            NextSegment := ((MenuRec."Display Order" - ParentOrder) div StepValue) + 1
        else
            NextSegment := 1;

        repeat
            "Display Order" := ParentOrder + (NextSegment * StepValue);

            MenuRec.Reset();
            MenuRec.SetRange("Display Order", "Display Order");

            NextSegment += 1;

        until not MenuRec.FindFirst();

    end;

    local procedure GetNextSegmentDigit(CurrentOrder: Integer; Level: Integer): Integer
    begin
        case Level of
            1:
                exit(((CurrentOrder div 100) mod 10) + 1);

            2:
                exit(((CurrentOrder div 10) mod 10) + 1);

            3:
                exit((CurrentOrder mod 10) + 1);
        end;

        exit(1);
    end;

    local procedure GenerateMenuCode()
    var
        ParentRec: Record "Menu Master";
    begin
        if "Parent Menu Code" = '' then
            exit;

        if not ParentRec.Get("Parent Menu Code") then
            exit;

        "Menu Code" := ParentRec."Menu Code" + '-' + Format("Display Order");
    end;
}

