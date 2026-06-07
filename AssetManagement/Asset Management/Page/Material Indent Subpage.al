page 33066125 "Material Indent Subpage"
{
    PageType = ListPart;
    SourceTable = "Material Indent Line";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Item No."; Rec."Item No.") { }
                field("Description"; Rec."Description") { }
                field("Fixed Asset"; Rec."Fixed Asset") { }
                field(Specification; Rec.Specification) { }
                field("Quantity"; Rec."Quantity") { }
                field("Available Quantity"; Rec."Available Quantity") { Editable = false; }
                field("Issued Quantity"; Rec."Issued Quantity") { Editable = false; }
                field("Remaining Quantity"; Rec."Remaining Quantity") { Editable = false; }
                field("Shortage Quantity"; Rec."Shortage Quantity") { Editable = false; }
                field("Issue Status"; Rec."Issue Status") { Editable = false; }
            }
        }
    }
}