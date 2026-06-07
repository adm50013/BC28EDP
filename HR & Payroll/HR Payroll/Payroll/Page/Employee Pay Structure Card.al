page 33066378 "Employee Pay Structure Card"
{
    PageType = Card;
    SourceTable = "Employee Pay Structure";
    ApplicationArea = All;
    Caption = 'Employee Pay Structure';

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Employee No."; Rec."Employee No.") { }
                field(Name; Rec.Name) { }
                field("Effective Date"; Rec."Effective Date") { }
                field("Structure Code"; Rec."Structure Code") { }
                field("Active"; Rec."Active") { }
            }

            part(Lines; "Emp Pay Structure Subpage")
            {
                SubPageLink =
                    "Employee No." = FIELD("Employee No."),
                    "Effective Date" = FIELD("Effective Date");
            }
        }
    }
}