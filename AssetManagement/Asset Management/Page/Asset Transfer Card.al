page 33066116 "Asset Transfer Card"
{
    PageType = Card;
    SourceTable = "Asset Deployment";
    Caption = 'Transfer Asset';
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(Current)
            {
                field("FA No."; Rec."FA No.") { Editable = false; }
                field(Description; Rec.Description) { Editable = false; }
                field("Assigned To"; Rec."Assigned To") { Editable = false; }
                field(Department; Rec.Department) { Editable = false; }
                field("Building"; Rec."Building") { Editable = false; }
                field("Floor"; Rec."Floor") { Editable = false; }
                field("Room"; Rec."Room") { Editable = false; }
            }

            group(NewLocation)
            {
                field("New Building"; NewBuilding) { TableRelation = "Building Master"; }
                field("New Floor"; NewFloor) { }
                field("New Room"; NewRoom) { }
                field("New Employee"; NewEmployee)
                {
                    TableRelation = Employee;
                }
            }
        }
    }



    actions
    {
        area(Processing)
        {

            action("Transfer Request")
            {
                Caption = 'Transfer Request';

                trigger OnAction()
                var
                    TransferReq: Record "Asset Transfer Request";
                begin
                    // 🔥 Validation
                    // if Rec."Assigned To" <> UserId then
                    //     Error('Only current holder can request transfer.');

                    if NewEmployee = '' then
                        Error('Please select target employee.');

                    // 🔹 Create Request
                    TransferReq.Init();
                    TransferReq."FA No." := Rec."FA No.";
                    TransferReq."Item No." := Rec."Item No.";
                    TransferReq.Description := rec.Description;
                    TransferReq."Indent No" := Rec."Indent No";
                    TransferReq."Issue No" := Rec."Issue No";
                    TransferReq."From Employee" := Rec."Assigned To";
                    TransferReq."To Employee" := NewEmployee;
                    TransferReq.Department := rec.Department;

                    TransferReq."From Building" := Rec."Building";
                    TransferReq."To Building" := NewBuilding;
                    TransferReq."To Floor" := NewFloor;
                    TransferReq."To Room" := NewRoom;

                    TransferReq."Request Date" := CurrentDateTime;
                    TransferReq.Status := TransferReq.Status::"Pending For Approval";
                    TransferReq.Insert();

                    // 🔹 Mark deployment as pending approval
                    Rec."Approval Status" := Rec."Approval Status"::Pending;
                    Rec.Modify();

                    Message('Transfer request sent for approval.');
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        // 🔹 Default values from current deployment
        if NewBuilding = '' then
            NewBuilding := Rec."Building";

        if NewRoom = '' then
            NewRoom := Rec."Room";

        // if NewEmployee = '' then
        //     NewEmployee := Rec."Assigned To";

        // Enum default
        if NewFloor = 0 then
            NewFloor := Rec."Floor";
    end;

    var
        NewBuilding: Code[20];
        NewFloor: Enum "Floor No.";
        NewRoom: Code[20];
        NewEmployee: Code[20];
}