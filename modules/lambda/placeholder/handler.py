def handler(event, context):
    """Placeholder handler. Replace with agent logic before production use."""
    print(f"CHAI agent invoked: {getattr(context, 'function_name', 'unknown')}")
    print(f"Event: {event}")
    return {"statusCode": 200, "body": "ok"}
