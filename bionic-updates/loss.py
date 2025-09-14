import torch
import torch.nn as nn
from torch import Tensor
import typer

from ..utils.common import Device


def masked_scaled_mse(
    output: Tensor,
    target: Tensor,
    weight: Tensor,
    node_ids: Tensor,
    mask: Tensor,
    lambda_: float,
    cl_weight: float,
    mse_weight: float,
    device=None,
) -> Tensor:
    """Masked and scaled MSE loss.
    """

    if device is None:
        device = Device()

    # Subset `target` to current batch and make dense
    target = target.to(device)
    target = target.adj_t[node_ids, node_ids].to_dense()
    # Assign different weights to 0 and non-zero edges
    w0 = target.clone()
    mask_0 = torch.abs(target) < 0.000001
    z = torch.sum(mask_0)
    n = target.shape[0] * target.shape[1]
    nz = n - z
    if mse_weight == -1:
        wp = 1
    else:
        #wp = z / nz / mse_weight
        wp = mse_weight
    w0[mask_0] = 1
    w0[~mask_0] = wp

    # debug
    q = torch.quantile(target[~mask_0],0.99)
    #typer.secho(str(torch.mean(output[mask_0])), fg=typer.colors.GREEN)
    #typer.secho(str(torch.mean(output[~mask_0])), fg=typer.colors.GREEN)
    #typer.secho(str(torch.sum(output[mask_0]> 0.99 * torch.min(output[~mask_0]))/z), fg=typer.colors.GREEN)
    #typer.secho(str(torch.sum(output[mask_0]> q)/z), fg=typer.colors.GREEN)
    #typer.secho(str(torch.mean((output[target>q] - target[target>q]) ** 2)), fg=typer.colors.GREEN)
    #typer.secho(str(torch.mean((output[~mask_0]-target[~mask_0]) ** 2)), fg=typer.colors.GREEN)
    #typer.secho('-----debug', fg=typer.colors.GREEN)

    #loss = lambda_ * weight * torch.mean(mask.reshape((-1, 1)) * (output - target) ** 2 * mask)
    loss = lambda_ * weight * torch.mean(mask.reshape((-1, 1)) * ((output - target) ** 2 * w0) * mask)

    return loss


#cls_criterion = nn.BCEWithLogitsLoss(reduction="none")
cls_criterion = None

def classification_loss(output: Tensor, target: Tensor, mask: Tensor, lambda_: float, cl_pos_weight: Tensor) -> Tensor:
    """Multi-label classification loss used when labels are provided.
    """
    global cls_criterion
    if cls_criterion is None:
        cls_criterion = nn.BCEWithLogitsLoss(reduction="none",pos_weight=cl_pos_weight)
    tmp_loss = cls_criterion(output, target)
    class_errors = torch.sum(tmp_loss,axis=0)
    loss = (1 - lambda_) * (mask.reshape((-1, 1)) * tmp_loss).mean()
#    loss = (1 - lambda_) * (mask.reshape((-1, 1)) * cls_criterion(output, target)).mean()
    return loss
