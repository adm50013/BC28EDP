page 33066120 "Department Asset Dashboard"
{
    PageType = CardPart;
    ApplicationArea = All;
    Caption = 'Department Asset Distribution';

    layout
    {
        area(content)
        {
            group(Chart)
            {
                field(Dept1; Dept1Txt) { ApplicationArea = All; }
                field(Dept2; Dept2Txt) { ApplicationArea = All; }
                field(Dept3; Dept3Txt) { ApplicationArea = All; }
                field(Dept4; Dept4Txt) { ApplicationArea = All; }
                field(Dept5; Dept5Txt) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        LoadChartData();
    end;

    var
        Dept1Txt: Text[100];
        Dept2Txt: Text[100];
        Dept3Txt: Text[100];
        Dept4Txt: Text[100];
        Dept5Txt: Text[100];

    local procedure LoadChartData()
    var
        Assign: Record "Asset Assignment";
        DeptCount: Dictionary of [Code[20], Integer];
        Dept: Code[20];
        Count: Integer;
        i: Integer;
    begin
        Assign.SetRange(Status, Assign.Status::Assigned);

        // 🔹 Count per department
        if Assign.FindSet() then
            repeat
                if DeptCount.ContainsKey(Assign.Department) then begin
                    DeptCount.Get(Assign.Department, Count);
                    DeptCount.Set(Assign.Department, Count + 1);
                end else
                    DeptCount.Add(Assign.Department, 1);
            until Assign.Next() = 0;

        // 🔹 Show top 5 (simple visual)
        i := 1;
        foreach Dept in DeptCount.Keys do begin
            DeptCount.Get(Dept, Count);

            case i of
                1:
                    Dept1Txt := Dept + '  ' + Format(Count) + '  ██████████';
                2:
                    Dept2Txt := Dept + '  ' + Format(Count) + '  ███████';
                3:
                    Dept3Txt := Dept + '  ' + Format(Count) + '  █████';
                4:
                    Dept4Txt := Dept + '  ' + Format(Count) + '  ███';
                5:
                    Dept5Txt := Dept + '  ' + Format(Count) + '  ██';
            end;

            i += 1;
            if i > 5 then
                break;
        end;
    end;
}