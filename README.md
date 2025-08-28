# 📦 dv_platform

Reusable **Data Vault 2.0 macros** for dbt.  
This package standardizes hubs, links, and satellites, and avoids repetitive SQL across projects.

---

## 🔧 Installation

Add to your analytics project’s `packages.yml`:

```yaml
packages:
  - git: "https://github.com/Jcjara/dv_platform.git"
    revision: main
  - package: dbt-labs/dbt_utils
    version: ">=1.1.1,<2.0"
```

Then run:

```bash
dbt deps
```

---

## 📐 Project structure

```
dv_platform/
├─ macros/
│  ├─ hashes/          # hash key generators
│  │   └─ hk256.sql
│  ├─ util/            # helpers (record_src, now_ts)
│  │   └─ record_src.sql
│  └─ dv/              # main DV macros (hub, link, sat)
│      ├─ dv_hub.sql
│      ├─ dv_link.sql
│      └─ dv_sat_select.sql
├─ seeds/              # (optional) entity registry
│   └─ registry_entities.csv
├─ models/ops/         # (optional) lineage / cost / growth monitoring
│   ├─ lineage_edges.sql
│   ├─ cost_hotspots.sql
│   └─ table_growth.sql
├─ dbt_project.yml
└─ README.md
```

---

## 🛠 Macros

### 🔑 `hk256(cols)`
Stable SHA-256 hash key for one or more columns.  

```sql
SELECT {{ hk256(['customer_id']) }} AS customer_hk FROM ...
```

---

### 🏛 `dv_hub(src_ref_name, bk_cols, hk_name, record_src)`
Generate a Hub model.

```sql
{{ config(unique_key='customer_hk') }}

{{ dv_platform.dv_hub(
    src_ref_name='stg_tpch__customer',
    bk_cols=['customer_id'],
    hk_name='customer_hk'
) }}
```

Produces a hub with:
- **Business key(s)**
- **Hash key**
- `load_dt`
- `record_src`

---

### 🔗 `dv_link(src_ref_name, keys, link_hk_name, record_src)`
Generate a Link model.

```sql
{{ config(unique_key='link_hk') }}

{{ dv_platform.dv_link(
    src_ref_name='stg_tpch__lineitem',
    keys=[
      {'alias':'order','cols':['order_id'],'hk':'order_hk'},
      {'alias':'part','cols':['part_id'],'hk':'part_hk'},
      {'alias':'supplier','cols':['supplier_id'],'hk':'supplier_hk'},
      {'alias':'line','cols':['line_number']}
    ],
    link_hk_name='link_order_part_supp_line_hk'
) }}
```

Produces a link with:
- All hub references
- Link hash key
- `load_dt`
- `record_src`

---

### 📑 `dv_sat_select(src_ref_name, hk_cols, attrs, hk_name, record_src)`
Generate a Satellite **SELECT**, to use inside a dbt snapshot.

```sql
{% snapshot sat_customer_attributes %}
{{
  config(
    unique_key='customer_hk',
    strategy='check',
    check_cols=['customer_name','nation_id','account_balance','market_segment','comment'],
    invalidate_hard_deletes=True
  )
}}

{{ dv_platform.dv_sat_select(
    src_ref_name='stg_tpch__customer',
    hk_cols=['customer_id'],
    attrs=['customer_name','nation_id','account_balance','market_segment','comment'],
    hk_name='customer_hk'
) }}

{% endsnapshot %}
```

Adds:
- Parent hash key
- Attribute columns
- `record_src`

---

## ⚙️ Variables

Set once in your **analytics project** (`dbt_project.yml`):

```yaml
vars:
  source_system: "TPCH"
```

Then every hub/link/sat gets consistent `record_src` without hardcoding.

---

## 📊 Optional: Ops models

For “think bigger” scenarios, package also includes optional models under `models/ops/`:

- **lineage_edges.sql** → table-to-table lineage from `ACCESS_HISTORY`
- **cost_hotspots.sql** → expensive queries from `QUERY_HISTORY`
- **table_growth.sql** → storage growth from `TABLE_STORAGE_METRICS`

These give metadata insights for large-scale deployments.

---

## ✅ Benefits

- No more repetitive SQL in hubs, links, satellites  
- Centralized macros → easy changes in one place  
- Metadata-driven option (via registry seeds)  
- Ready to scale to **larger datasets / more source systems**
