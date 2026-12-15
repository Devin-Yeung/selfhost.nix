import base64
import json
import struct
import time
import uuid

machine.wait_for_unit("victoriametrics.service")
machine.wait_for_unit("victorialogs.service")
machine.wait_for_unit("victoriatraces.service")
machine.wait_for_unit("vector.service")
machine.wait_for_unit("grafana.service")
machine.wait_for_open_port(4318)
machine.wait_until_succeeds("curl -fsS http://127.0.0.1:3000/api/health", timeout=120)

GRAFANA = "http://127.0.0.1:3000"
# Anonymous Admin is the module default, so the API needs no credentials here.
EXPECTED_DATASOURCE_PLUGINS = {"prometheus", "jaeger", "victoriametrics-logs-datasource"}
DATASOURCE_UIDS = ["vm", "vl", "vt"]

installed = {
    plugin["id"]
    for plugin in json.loads(machine.succeed(f"curl -fsS '{GRAFANA}/api/plugins?type=datasource'"))
}
missing = EXPECTED_DATASOURCE_PLUGINS - installed
assert not missing, f"Grafana is missing datasource plugins: {sorted(missing)}"

for uid in DATASOURCE_UIDS:
    machine.wait_until_succeeds(
        f"curl -fsS {GRAFANA}/api/datasources/uid/{uid}/health | jq -e '.status == \"OK\"'",
        timeout=120,
    )

# The Vector OTLP HTTP source expects protobuf; encode only the fields used here.
def varint(value):
    result = bytearray()
    while value >= 128:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result + bytes([value]))

def field(number, value):
    return varint((number << 3) | 2) + varint(len(value)) + value

def fixed64(number, value):
    return varint((number << 3) | 1) + struct.pack("<Q", value)

def send(signal, payload):
    encoded = base64.b64encode(payload).decode()
    machine.succeed(
        f"echo {encoded} | base64 -d | curl -fsS -X POST "
        f"-H 'Content-Type: application/x-protobuf' --data-binary @- "
        f"http://127.0.0.1:4318/v1/{signal}"
    )

trace_id = uuid.uuid4().hex
span_id = uuid.uuid4().hex[:16]
metric_name = "selfhost_smoke_" + uuid.uuid4().hex
span_name = "selfhost-smoke-" + trace_id
now = time.time_ns()
resource = field(1, field(1, b"service.name") + field(2, field(1, b"selfhost-smoke")))

point = fixed64(3, now) + varint(4 << 3 | 1) + struct.pack("<d", 42.5)
metric = field(1, metric_name.encode()) + field(5, field(1, point))
send("metrics", field(1, field(1, resource) + field(2, field(2, metric))))

span = (field(1, bytes.fromhex(trace_id)) + field(2, bytes.fromhex(span_id))
        + field(5, span_name.encode()) + varint(6 << 3) + varint(1)
        + fixed64(7, now) + fixed64(8, now + 1000000))
send("traces", field(1, field(1, resource) + field(2, field(2, span))))

machine.wait_until_succeeds(
    f"curl -fsSG http://127.0.0.1:8428/api/v1/query --data-urlencode 'query={metric_name}' "
    '''| jq -e '.status == "success" and any(.data.result[]; .value[1] == "42.5")' ''', timeout=120
)
machine.wait_until_succeeds(
    "curl -fsSG http://127.0.0.1:10428/select/jaeger/api/traces "
    "--data-urlencode 'service=selfhost-smoke' "
    f'''| jq -e '.data[] | select(.traceID == "{trace_id}") '''
    f'''| .spans[] | select(.operationName == "{span_name}")' ''', timeout=120
)

# Query through Grafana's datasource proxy, the same path the Explore UI uses.
machine.wait_until_succeeds(
    f"curl -fsSG {GRAFANA}/api/datasources/proxy/uid/vm/api/v1/query "
    f"--data-urlencode 'query={metric_name}' "
    '''| jq -e '.status == "success" and any(.data.result[]; .value[1] == "42.5")' ''', timeout=120
)
machine.wait_until_succeeds(
    f"curl -fsSG {GRAFANA}/api/datasources/proxy/uid/vt/api/traces "
    "--data-urlencode 'service=selfhost-smoke' "
    f'''| jq -e '.data[] | select(.traceID == "{trace_id}") '''
    f'''| .spans[] | select(.operationName == "{span_name}")' ''', timeout=120
)
