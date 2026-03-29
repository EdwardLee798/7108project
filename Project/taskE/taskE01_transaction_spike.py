import pandas as pd


def find_spikes(df: pd.DataFrame, direction: str) -> pd.DataFrame:
    """
    Find accounts with more than 5 transactions within any 3-step window.
    The input dataframe must contain:
        account_id, direction, step, is_fraud, is_flagged_fraud
    """
    results = []

    for account_id, group in df.groupby("account_id"):
        step_counts = group.groupby("step").size().sort_index()

        # Slide a 3-step window over observed steps
        steps = step_counts.index.tolist()
        for start_step in steps:
            end_step = start_step + 2
            window_count = step_counts[(step_counts.index >= start_step) &
                                       (step_counts.index <= end_step)].sum()

            if window_count > 5:
                fraud_related = (
                    ((group["step"] >= start_step) & (group["step"] <= end_step)) &
                    ((group["is_fraud"] == 1) | (group["is_flagged_fraud"] == 1))
                ).sum()

                results.append({
                    "account_id": account_id,
                    "direction": direction,
                    "window_start": int(start_step),
                    "window_end": int(end_step),
                    "window_tx_count": int(window_count),
                    "fraud_related_transactions": int(fraud_related)
                })

    if not results:
        return pd.DataFrame(columns=[
            "account_id", "direction", "window_start",
            "window_end", "window_tx_count",
            "fraud_related_transactions"
        ])

    result_df = pd.DataFrame(results)

    # Keep strongest spike per account per direction
    result_df = (
        result_df.sort_values(
            by=["window_tx_count", "fraud_related_transactions"],
            ascending=[False, False]
        )
        .drop_duplicates(subset=["account_id", "direction"])
        .sort_values(
            by=["window_tx_count", "fraud_related_transactions"],
            ascending=[False, False]
        )
    )

    return result_df.head(20)


if __name__ == "__main__":
    # Replace with exported CSV paths
    outgoing_df = pd.read_csv("C:/Users/LEE/Desktop/sem2/5NDA/Project/queries/taskE01_outgoing.csv")
    incoming_df = pd.read_csv("C:/Users/LEE/Desktop/sem2/5NDA/Project/queries/taskE01_incoming.csv")

    outgoing_spikes = find_spikes(outgoing_df, "OUT")
    incoming_spikes = find_spikes(incoming_df, "IN")

    outgoing_spikes.to_csv("C:/Users/LEE/Desktop/sem2/5NDA/Project/queries/taskE01_outgoing_spikes.csv", index=False)
    incoming_spikes.to_csv("C:/Users/LEE/Desktop/sem2/5NDA/Project/queries/taskE01_incoming_spikes.csv", index=False)

    print("Top outgoing spikes:")
    print(outgoing_spikes)

    print("\nTop incoming spikes:")
    print(incoming_spikes)