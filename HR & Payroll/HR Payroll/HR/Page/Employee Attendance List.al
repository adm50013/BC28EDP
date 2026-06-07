page 33066390 "Employee Attendance List"
{
    PageType = List;
    SourceTable = "Employee Attendance";
    Caption = 'Employee Attendance';
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Employee No."; Rec."Employee No.") { }
                field("Employee Name"; Rec."Employee Name") { }
                field("Date"; Rec."Date") { }
                field("HR Group Code"; Rec."HR Group Code") { }
                field("Default Shift"; Rec."Default Shift") { StyleExpr = ShiftStyleTxt; }
                field("Shift Code"; Rec."Shift Code") { }
                field("Start Time"; Rec."Start Time") { }
                field("End Time"; Rec."End Time") { }
                field("In Time"; Rec."In Time")
                {
                    Editable = false;
                    StyleExpr = InTimeStyleTxt;
                }
                field("Out Time"; Rec."Out Time")
                {

                    Editable = false;
                    StyleExpr = OutTimeStyleTxt;
                }

                field("Working Hours"; Rec."Working Hours")
                {
                    Editable = false;
                }
                field("Late Entry"; Rec."Late Entry") { }
                field("Early Exit"; Rec."Early Exit") { }
                field(Status; Rec.Status)
                {
                    Editable = false;
                    StyleExpr = StatusTxt;
                }

                field("Is Holiday"; Rec."Is Holiday") { Editable = false; }
                field("Is Weekly Off"; Rec."Is Weekly Off") { Editable = false; }
                field("Is Leave"; Rec."Is Leave") { Editable = false; }
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        StatusTxt := GetStatusStyle();
        // TimeStyle := GetTimeStyle();
        SetShiftStyle();
        SetInTimeStyle();
        SetOutTimeStyle();

    end;

    local procedure GetStatusStyle(): Text
    begin
        case Rec.Status of
            Rec.Status::Present:
                exit('Favorable');     // 🟢 Green

            Rec.Status::Absent:
                exit('Unfavorable');   // 🔴 Red

            Rec.Status::Holiday:
                exit('StandardAccent'); // 🔵 Blue

            Rec.Status::WeeklyOff:
                exit('Standard');     // 🟡 Yellow

            Rec.Status::Leave:
                exit('Ambiguous');     // 🟣 Purple

            Rec.Status::HalfDay:
                exit('AttentionAccent'); // 🟠 Orange
        end;
    end;

    // local procedure GetTimeStyle(): Text
    // begin
    //     if Rec."Late Entry" and Rec."Early Exit" then
    //         TimeStyle := 'Unfavorable'       // 🔴 Red
    //     else
    //         if Rec."Late Entry" or Rec."Early Exit" then
    //             TimeStyle := 'AttentionAccent' // 🟠 Orange
    //         else
    //             TimeStyle := 'Favorable';
    // end;

    local procedure SetShiftStyle()
    begin
        if Rec."Default Shift" = '' then begin
            ShiftStyleTxt := '';
            exit;
        end;

        if Rec."Shift Code" <> Rec."Default Shift" then
            ShiftStyleTxt := 'Ambiguous'   // 🔵 shift changed
        else
            ShiftStyleTxt := '';
    end;

    local procedure SetInTimeStyle()
    begin
        if Rec."Late Entry" then
            InTimeStyleTxt := 'Attention'   // 🔴 late
        else
            InTimeStyleTxt := '';
    end;

    local procedure SetOutTimeStyle()
    begin
        if Rec."Early Exit" then
            OutTimeStyleTxt := 'Attention'   // 🔴 early leave
        else
            OutTimeStyleTxt := '';
    end;

    var
        StatusTxt: Text[20];
        TimeStyle: Text[20];
        ShiftStyleTxt: Text;
        InTimeStyleTxt: Text;
        OutTimeStyleTxt: Text;
}