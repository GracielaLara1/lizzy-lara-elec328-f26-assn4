using UnityEngine;

public class CircularMovement : MonoBehaviour
{
    public float radius = 3f;
    public float speed = 30f;
    public Vector3 centerOffset = Vector3.zero;

    private Vector3 center;
    private float angle = 0f;

    void Start()
    {
        center = transform.position + centerOffset;
    }

    void Update()
    {
        angle += speed * Mathf.Deg2Rad * Time.deltaTime;

        float x = Mathf.Cos(angle) * radius;
        float z = Mathf.Sin(angle) * radius;

        transform.position = center + new Vector3(x, z, 0f); ;
    }
}