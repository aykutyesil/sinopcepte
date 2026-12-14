import { tabRoute } from "@/components/TabRoute";

const route = tabRoute("dolmus");
export const generateMetadata = route.generateMetadata;
export default route.Page;
