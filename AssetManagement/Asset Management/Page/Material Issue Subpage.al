page 33066128 "Material Issue Subpage"
{
    PageType = ListPart;
    SourceTable = "Material Issue Line";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field("Fixed Asset"; Rec."Fixed Asset") { Editable = false; }
                field(Specification; Rec.Specification) { }
                field("Quantity"; Rec."Quantity") { }
                field("Indent No."; Rec."Indent No.") { }
                field("Indent Line No."; Rec."Indent Line No.") { }

            }
        }
    }
}