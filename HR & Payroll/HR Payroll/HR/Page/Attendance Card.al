page 33066391 "Attendance Card"
{
    PageType = Card;
    SourceTable = "Employee Attendance";
    Caption = 'Attendance Card';
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Employee No."; Rec."Employee No.") { }
                field("Employee Name"; Rec."Employee Name") { }
                field("Date"; Rec."Date") { }
            }

            group("Time Details")
            {
                field("In Time"; Rec."In Time") { }
                field("Out Time"; Rec."Out Time") { }
                field("Working Hours"; Rec."Working Hours") { Editable = false; }
            }

            group("StatusGU")
            {
                field(Status; Rec.Status) { Editable = false; }
                field("Is Holiday"; Rec."Is Holiday") { }
                field("Is Weekly Off"; Rec."Is Weekly Off") { }
                field("Is Leave"; Rec."Is Leave") { }
            }
        }
    }
}