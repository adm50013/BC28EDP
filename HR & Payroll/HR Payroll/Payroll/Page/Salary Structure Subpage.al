page 33066372 "Salary Structure Subpage"
{
    PageType = ListPart;
    SourceTable = "Salary Structure Line";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Component Code"; Rec."Component Code") { }
                field("Component Name"; Rec."Component Name") { Editable = false; }
                field("Calculation Type"; Rec."Calculation Type") { Editable = false; }
                field(Type; Rec.Type) { Editable = false; }
                field(Value; Rec.Value) { }

            }
        }
    }
}