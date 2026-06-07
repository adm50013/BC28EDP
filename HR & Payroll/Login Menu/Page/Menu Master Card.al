page 33066408 "Menu Master Card"
{
    PageType = Card;
    SourceTable = "Menu Master";
    ApplicationArea = all;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Menu Code"; Rec."Menu Code") { }
                field("Display Name"; Rec."Display Name") { }
                field("Parent Menu Code"; Rec."Parent Menu Code") { Visible = false; }
                field(URL; Rec.URL) { }
                field(Icon; Rec.Icon) { }
                field("Display Order"; Rec."Display Order") { }
            }
        }
    }
}