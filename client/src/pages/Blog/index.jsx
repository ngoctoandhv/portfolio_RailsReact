import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import axios from "axios";

function Blog() {
  const { slug } = useParams();
  const [posts, setPosts] = useState([]);
  const [post, setPost] = useState(null);

  useEffect(() => {
    if (slug) {
      axios.get(`/api/v1/posts/${slug}`).then((res) => setPost(res.data));
    } else {
      axios.get("/api/v1/posts").then((res) => setPosts(res.data));
    }
  }, [slug]);

  if (slug) {
    return (
      <main>
        {post ? (
          <article>
            <h1>{post.title}</h1>
            <p>{post.content}</p>
          </article>
        ) : (
          <p>Loading...</p>
        )}
      </main>
    );
  }

  return (
    <main>
      <h1>Blog</h1>
      <ul>
        {posts.map((p) => (
          <li key={p.id}>
            <a href={`/blog/${p.slug}`}>{p.title}</a>
          </li>
        ))}
      </ul>
    </main>
  );
}

export default Blog;
