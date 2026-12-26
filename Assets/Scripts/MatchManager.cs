using UnityEngine;

namespace AliAsan.Futsal
{
    public sealed class MatchManager : MonoBehaviour
    {
        public static MatchManager Instance { get; private set; }

        public int HomeScore { get; private set; }
        public int AwayScore { get; private set; }

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
        }

        public void AddHomeGoal()
        {
            HomeScore++;
            Debug.Log($"Home team scored. {HomeScore} - {AwayScore}");
        }

        public void AddAwayGoal()
        {
            AwayScore++;
            Debug.Log($"Away team scored. {HomeScore} - {AwayScore}");
        }

        public void ResetMatch()
        {
            HomeScore = 0;
            AwayScore = 0;
        }
    }
}
