const exampleImages = {
  'seed-v1-01': 'demo-coconut-husks.jpg',
  'seed-v1-02': 'demo-coconut-grove-husks.jpg',
  'seed-v1-03': 'demo-rice-straw.jpg',
  'seed-v1-04': 'demo-banana-stem.jpg',
  'seed-v1-07': 'demo-fabric-basket.jpg',
  'seed-v1-08': 'demo-covered-rice-straw.jpg',
};

export function postImage(db, post) {
  const example = post.demo && exampleImages[post.id];
  if (example) return `${import.meta.env.BASE_URL}${example}`;
  return post.image_path ? db.storage.from('post-images').getPublicUrl(post.image_path).data.publicUrl : null;
}
