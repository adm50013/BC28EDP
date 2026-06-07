page 33066400 "Employee Punch"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Employee Punch";
    SourceTableView = sorting("Employee No.", "Punch DateTime") order(ascending);

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Entry No."; Rec."Entry No.")
                {

                }
                field("Employee No."; Rec."Employee No.") { }
                field(Name; Rec.Name) { }
                field("Punch Date"; Rec."Punch Date") { }
                field("Punch DateTime"; Rec."Punch DateTime") { }
                field(Processed; Rec.Processed) { }
                field("Device SN"; Rec."Device SN") { }
                // field(Source; Rec.Source) { }
            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action("GenerateDemoPunch")
            {

            }
        }
    }
}