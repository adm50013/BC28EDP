codeunit 33066116 "Asset Lifecycle Mgt"
{
    procedure CreateAssetAssignmentFromIssue(
        FANo: Code[20];
        EmployeeNo: Code[20];
        Department: Code[20];
        IssueLine: Record "Material Issue Line")
    var
        Assign: Record "Asset Assignment";
    begin
        Assign.SetRange("FA No.", FANo);
        Assign.SetRange(Status, Assign.Status::Assigned);

        if Assign.FindFirst() then
            Error('Asset %1 already assigned.', FANo);

        Assign.Init();
        Assign."Entry No." := GetNextEntryNo();
        Assign."FA No." := FANo;
        Assign."Item No" := IssueLine."Item No.";
        Assign.Validate("Indent No.", IssueLine."Indent No.");
        Assign."Employee No." := EmployeeNo;
        Assign.Department := Department;
        Assign."Assigned Date" := Today();
        Assign.Status := Assign.Status::Assigned;
        Assign.Insert();
    end;

    local procedure GetNextEntryNo(): Integer
    var
        Assign: Record "Asset Assignment";
    begin
        if Assign.FindLast() then
            exit(Assign."Entry No." + 1)
        else
            exit(1);
    end;

    // =========================
    // 🔹 ASSIGNMENT
    // =========================


    local procedure HandleAssignmentTransfer(FANo: Code[20]; NewEmployee: Code[20])
    var
        Assign: Record "Asset Assignment";
        OldAssign: Record "Asset Assignment";
        FA: Record "Fixed Asset";
    begin
        // 🔥 Get current active assignment
        Assign.SetRange("FA No.", FANo);
        Assign.SetRange(Status, Assign.Status::Assigned);

        if not Assign.FindFirst() then
            Error('No active assignment found.');

        // 🔥 1. Copy current record → OLD history
        // OldAssign := Assign;

        // OldAssign."Entry No." := GetNextEntryNo();
        // OldAssign.Status := OldAssign.Status::Transferred;
        // OldAssign."Returned Date" := Today();

        // OldAssign.Insert();

        // 🔥 2. Update SAME record → new employee
        Assign."Employee No." := NewEmployee;
        Assign."Assigned Date" := Today();
        Assign.Status := Assign.Status::Assigned;

        Assign.Modify();

        // MOdify in Fixed Asset
        FA.Get(FANo);
        FA.Validate("Responsible Employee", NewEmployee);
        FA.Modify();
    end;

    // =========================
    // 🔹 MOVEMENT (CENTRAL)
    // =========================
    procedure InsertMovement(

       AssetTransferRequest: Record "Asset Transfer Request";

       MovementType: Option)
    var
        Movement: Record "Asset Movement Ledger";
    begin
        Movement.Init();

        Movement."FA No." := AssetTransferRequest."FA No.";
        Movement."Item No." := AssetTransferRequest."Item No.";
        Movement.Description := AssetTransferRequest.Description;

        // Movement."From Building" := Deploy."Building";
        // Movement."From Floor" := Deploy."Floor";
        // Movement."From Room" := Deploy."Room";
        Movement."From Employee" := AssetTransferRequest."From Employee";

        // Movement."To Building" := ToBuilding;
        // Movement."To Floor" := ToFloor;
        // Movement."To Room" := ToRoom;
        Movement."To Employee" := AssetTransferRequest."To Employee";

        Movement."Movement Type" := MovementType;
        Movement."Posting Date" := CurrentDateTime;

        Movement.Insert();
    end;

    // =========================
    // 🔹 TRANSFER
    // =========================
    procedure TransferAssetFromRequest(Request: Record "Asset Transfer Request")
    var
        Deploy: Record "Asset Deployment";
        Movement: Record "Asset Movement Ledger";
    begin
        // Deploy := GetActiveDeployment(Request."FA No.");

        InsertMovement(Request, Movement."Movement Type"::Transfer);

        HandleAssignmentTransfer(Request."FA No.", Request."To Employee");

        //  UpdateDeploymentAfterTransfer(Deploy, Request);
    end;

    // =========================
    // 🔹 RETURN
    // =========================
    // procedure ReturnAsset(var Deploy: Record "Asset Deployment")
    // var
    //     Movement: Record "Asset Movement Ledger";
    // begin
    //     ValidateReturn(Deploy);

    //     InsertMovement(
    //         Deploy,
    //         'STORE',
    //         Deploy."Floor",
    //         '',
    //         '',
    //         Movement."Movement Type"::Return
    //     );
    //     UpdateDeploymentAfterReturn(Deploy);
    // end;

    // =========================
    // 🔹 DEPLOYMENT HELPERS
    // =========================
    local procedure GetActiveDeployment(FANo: Code[20]): Record "Asset Deployment"
    var
        Deploy: Record "Asset Deployment";
    begin
        Deploy.SetRange("FA No.", FANo);
        Deploy.SetRange(Status, Deploy.Status::Active);

        if not Deploy.FindFirst() then
            Error('No active deployment found.');

        exit(Deploy);
    end;

    local procedure UpdateDeploymentAfterTransfer(var Deploy: Record "Asset Deployment"; Request: Record "Asset Transfer Request")
    var
        FA: Record "Fixed Asset";
    begin
        Deploy."Approval Status" := Deploy."Approval Status"::Approved;
        Deploy."Assigned To" := Request."To Employee";
        Deploy."Building" := Request."To Building";
        Deploy."Floor" := Request."To Floor";
        Deploy."Room" := Request."To Room";
        Deploy.Modify();
    end;

    local procedure UpdateDeploymentAfterReturn(var Deploy: Record "Asset Deployment")
    begin
        Deploy.Status := Deploy.Status::Removed;
        Deploy."Deployment Status" := Deploy."Deployment Status"::Pending;
        Deploy."Assigned To" := '';
        Deploy."Building" := 'STORE';
        Deploy."Room" := '';
        Deploy.Modify();
    end;

    local procedure ValidateReturn(Deploy: Record "Asset Deployment")
    begin
        if Deploy.Status <> Deploy.Status::Active then
            Error('Only active assets can be returned.');
    end;

    local procedure UpdateIndentLine(IssueLine: Record "Material Issue Line")
    var
        IndentLine: Record "Material Indent Line";
        PendingQty: Decimal;
    begin
        // 🔥 If no indent → skip
        if IssueLine."Indent No." = '' then
            exit;

        // 🔹 Get related indent line
        if not IndentLine.Get(IssueLine."Indent No.", IssueLine."Indent Line No.") then
            Error('Indent Line not found.');

        // 🔹 Prevent over-issue
        if IndentLine."Issued Quantity" + IssueLine.Quantity > IndentLine.Quantity then
            Error(
                'Cannot issue more than requested. Requested: %1, Already Issued: %2, Trying to Issue: %3',
                IndentLine.Quantity,
                IndentLine."Issued Quantity",
                IssueLine.Quantity);

        // 🔹 Update issued quantity
        IndentLine."Issued Quantity" += IssueLine.Quantity;

        // 🔹 Calculate pending
        PendingQty := IndentLine.Quantity - IndentLine."Issued Quantity";

        // 🔹 Update status
        if PendingQty <= 0 then begin
            IndentLine."Issue Status" := IndentLine."Issue Status"::Completed;
            IndentLine."Shortage Quantity" := 0;
        end else begin
            IndentLine."Issue Status" := IndentLine."Issue Status"::Partial;
        end;

        // 🔹 Save changes
        IndentLine.Modify();
    end;

}