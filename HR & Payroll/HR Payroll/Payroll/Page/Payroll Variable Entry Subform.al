page 33066418 "Payroll Variable Entry Subform"
{
    PageType = ListPart;
    SourceTable = "Payroll Variable Entry Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Employee No."; Rec."Employee No.")
                {
                }
                field(Name; Rec.Name)
                {
                }
                field(Amount; Rec.Amount)
                {
                }
            }
        }
    }
}