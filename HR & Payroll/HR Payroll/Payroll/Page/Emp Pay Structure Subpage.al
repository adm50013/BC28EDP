page 33066377 "Emp Pay Structure Subpage"
{
    PageType = ListPart;
    SourceTable = "Employee Pay Structure Line";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Component Code"; Rec."Component Code") { }
                field("Component Name"; Rec."Component Name") { Editable = false; }
                field(Type; Rec.Type) { Editable = false; }
                field("Calculation Type"; Rec."Calculation Type") { Editable = false; }
                field("Default Value"; Rec."Default Value") { Editable = false; }
                field(Amount; Rec.Amount)
                {
                    Editable = Rec."Calculation Type" = Rec."Calculation Type"::Fixed;
                }
                field("Manual Override"; Rec."Manual Override") { Editable = false; }
            }
        }
    }
}