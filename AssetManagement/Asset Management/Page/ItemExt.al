pageextension 33066111 ItemExt extends "Item Card"
{



    layout
    {
        // Add changes to page layout here

        addafter("Over-Receipt Code")
        {
            field("Is Asset"; Rec."Is Asset") { ApplicationArea = all; }
            field("FA Class Code"; Rec."FA Class Code") { ApplicationArea = all; }
            field("FA Subclass Code"; Rec."FA Subclass Code") { ApplicationArea = all; }
            field("Default Depreciation Book"; Rec."Default Depreciation Book") { ApplicationArea = all; }
            field("FA Posting Group"; Rec."FA Posting Group") { ApplicationArea = all; }
        }

    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}