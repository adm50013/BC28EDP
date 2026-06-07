page 33066370 "Shift Master Card"
{
    PageType = Card;
    SourceTable = "Shift Master";
    Caption = 'Shift Master';
    ApplicationArea = All;


    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                }

                field("Description"; Rec."Description")
                {
                    ApplicationArea = All;
                }
            }

            group("Shift Timing")
            {
                Caption = 'Shift Timing';

                field("Start Time"; Rec."Start Time")
                {
                    ApplicationArea = All;
                }

                field("End Time"; Rec."End Time")
                {
                    ApplicationArea = All;
                }

                field("Working Hours"; Rec."Working Hours")
                {
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Night Shift"; Rec."Night Shift")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }

            group("Attendance Rules")
            {
                Caption = 'Attendance Rules';

                // field("Grace Time (Min)"; Rec."Grace Time (Min)")
                // {
                //     ApplicationArea = All;
                // }
                field("Late Grace Time (Min)"; Rec."Late Grace Time (Min)") { }
                field("Early Exit Grace Time (Min)"; Rec."Early Exit Grace Time (Min)") { }

                field("Min Half Day Hours"; Rec."Min Half Day Hours")
                {
                    ApplicationArea = All;
                }

                field("Min Full Day Hours"; Rec."Min Full Day Hours")
                {
                    ApplicationArea = All;
                }
                field("Punch Capture Before (Min)"; Rec."Punch Capture Before (Min)")
                {
                    //Editable = false; 
                }
                field("Punch Capture After (Min)"; Rec."Punch Capture After (Min)")
                {
                    //Editable = false; 
                }
            }
        }
    }

}