import pandas as pd
import matplotlib.pyplot as plt


def plot_fraud_timeline(csv_path: str, output_path: str) -> None:
    df = pd.read_csv(csv_path)

    if "step" not in df.columns or "fraud_count" not in df.columns:
        raise ValueError("Input CSV must contain 'step' and 'fraud_count' columns.")

    plt.figure(figsize=(10, 5))
    plt.plot(df["step"], df["fraud_count"])
    plt.xlabel("Step")
    plt.ylabel("Fraud Count")
    plt.title("Fraud Activity Timeline")
    plt.tight_layout()
    plt.savefig(output_path, dpi=300)
    plt.close()


if __name__ == "__main__":
    plot_fraud_timeline(
        csv_path="C:/Users/LEE/Desktop/sem2/5NDA/Project/queries/E03_fraud_timeline.csv",
        output_path="C:/Users/LEE/Desktop/sem2/5NDA/Project/queries/E03_fraud_timeline.png"
    )