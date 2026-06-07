page 33066133 "Purchase Indent Subpage"
{
    PageType = ListPart;
    SourceTable = "Purchase Indent Line";
    ApplicationArea = All;
    DelayedInsert = true;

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
                field("Indent No."; Rec."Indent No.") { }
                field("Indent Line No."; Rec."Indent Line No.") { }
            }
        }
    }
}