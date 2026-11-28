# Showcase seed content

The current KachraGram Supabase project already has both migrations applied. For a different project, run `supabase/demo_interactions.sql` first if its demo interaction tables do not yet exist, then run `supabase/seed_showcase.sql` after `part3.sql`. The showcase seed is safe to rerun: it updates only its eight `seed-v1-*` records, hides the former examples without deleting them, and preserves attached image paths and real user interactions.

| ID | Type | Material | General location |
| --- | --- | --- | --- |
| `seed-v1-01` | Available | Coconut husk | Alappuzha, Kerala |
| `seed-v1-02` | Available | Coconut husk | Cherthala, Kerala |
| `seed-v1-03` | Available | Rice straw | Kottayam, Kerala |
| `seed-v1-04` | Available | Banana pseudostem | Mysuru, Karnataka |
| `seed-v1-05` | Wanted | Rice straw | Kochi, Kerala |
| `seed-v1-06` | Wanted | Coconut husk | Ambalappuzha, Kerala |
| `seed-v1-07` | Made from Waste | Fabric scraps | Pune, Maharashtra |
| `seed-v1-08` | Learn | Rice straw | Haripad, Kerala |

Examples are fictional and have no images by default. The numeric `seeded_likes` and `seeded_example_comments` are separate from real user likes and comments in `demo_post_likes` and `demo_post_comments`.

## Add an image later

Upload an image you have permission to use to the public `post-images` Storage bucket using the Supabase dashboard. Then set the example's `image_path` to its path **within that bucket**, for example:

```sql
update public.feed_demo_examples
set image_path = 'showcase/your-image.jpg'
where id = 'seed-v1-01';
```

Repeat for the other IDs. The seed does not overwrite image paths when rerun. Dashboard/SQL changes require project administrator access; ordinary users cannot edit seeded examples.

## Test requests safely

Fictional owners cannot receive or accept requests. Open an Available example and choose **Create a real listing from this example**, replace the details with truthful information, and publish it under a real account. A second account can request the real listing; the first account can then review it in My Activity. This creates an actual post and individual request, not a simulated acceptance.
