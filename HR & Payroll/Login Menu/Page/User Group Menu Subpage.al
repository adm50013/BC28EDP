page 33066410 "User Group Menu Subpage"
{
    PageType = Listpart;
    SourceTable = "User Group Menu Line";
    ApplicationArea = all;
    // Editable = false;


    layout
    {
        area(Content)
        {
            repeater(MenuTree)
            {
                // ShowAsTree = true;
                // IndentationColumn = Rec."Hierarchy Level";


                field("Menu Code"; Rec."Menu Code") { }

                field("Display Name"; Rec."Display Name") { }
                field(URL; Rec.URL) { }
                field(Icon; Rec.Icon) { }
            }
        }
    }
}